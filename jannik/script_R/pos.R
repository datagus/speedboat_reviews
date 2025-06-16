# R-package/cleaning_txt_file.R

# Load required packages
library(tm)        # Basic text mining operations
library(udpipe)    # NL Processing (POS & NER)
library(pbapply)   # Progressbar
library(textstem)  # Wordstemming & Lemmatization
library(hunspell)  # Spell checking & Word validation

# Set progress bar style
pboptions(style = 3, type = "timer")

filter_words_in_txt <- function(dir_in, pos_tags = c("NOUN", "PROPN"), rewrite = FALSE, language = "en", 
                              min_words, min_nouns, remove_named_entities = TRUE,
                              min_word_freq = 2, max_word_freq_pct = 0.1) {
  # Load stopwords
  sw <- stopwords(kind = language)
  
  # Add custom stopwords
  custom_stopwords <- c(
    # Common abbreviations
    "et", "al", "etc", "ie", "eg", "vs", "viz", "i.e", "e.g",
    # Common technical terms
    "http", "https", "www", "com", "org", "net", "edu",
    # Common document terms
    "issn", "isbn", "doi", "fig", "table", "page", "pp", "vol", "no",
    # Common academic terms
    "chapter", "section", "abstract", "introduction", "conclusion",
    # Common measurement terms
    "mm", "cm", "m", "km", "kg", "g", "mg", "l", "ml",
    # Common time terms
    "jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec",
    # Common location terms
    "north", "south", "east", "west", "n", "s", "e", "w",
    # Common mathematical terms
    "plus", "minus", "times", "divided", "equals", "percent", "percentage"
  )
  
  # Combine standard and custom stopwords
  all_stopwords <- unique(c(sw, custom_stopwords))
  
  # Create output directory if not rewriting
  if (!rewrite) {
    dir_filtered <- file.path(dir_in, "r_filtered")
    if (!dir.exists(dir_filtered)) dir.create(dir_filtered)
  }
  
  # List all .txt files
  files <- list.files(path = dir_in, pattern = "\\.txt$", full.names = TRUE)
  
  # Initialize results list
  results <- list()
  
  # Process each file using pblapply (progress bar version of lapply)
  results <- pblapply(files, function(f) {
    tryCatch({
      # Read and clean text
      txt_lines <- readLines(f, encoding = "UTF-8", warn = FALSE)
      txt <- paste(txt_lines, collapse = " ")
      
      # Convert to lowercase and remove numbers
      txt <- tolower(txt)
      txt <- gsub("[0-9]+", "", txt)  # Remove numbers
      txt <- gsub("\\s+", " ", txt)   # Normalize whitespace
      
      # Check word count
      word_count <- length(unlist(strsplit(txt, split = "\\s+")))
      if (word_count < min_words) {
        return(list(
          file = basename(f),
          status = "skipped",
          reason = paste("Less than", min_words, "words"),
          word_count = word_count,
          noun_percentage = NA
        ))
      }
      
      # Check if the model file already exists
      model_path <- file.path(getwd(), "english-ewt-ud-2.5-191206.udpipe")
      if (!file.exists(model_path)) {
        # Download the model if it doesn't exist
        model <- udpipe_download_model(language = "english")
      } else {
        # Load the existing model
        model <- list(file_model = model_path)
      }
      
      # Load the model
      udpipe_model <- udpipe_load_model(model$file_model)
      annotated <- udpipe_annotate(udpipe_model, x = txt)
      annotated_df <- as.data.frame(annotated)
      
      # Identify named entities
      if (remove_named_entities) {
        # Get named entities using udpipe's NER capabilities
        entities <- unique(annotated_df$token[annotated_df$upos == "PROPN"])
        # Add them to stopwords
        all_stopwords <- unique(c(all_stopwords, tolower(entities)))
      }
      
      # Calculate word frequencies
      word_freq <- table(annotated_df$token)
      total_words <- sum(word_freq)
      freq_threshold <- total_words * max_word_freq_pct
      
      # Filter tokens based on pos_tags and additional criteria
      filtered_tokens <- annotated_df$token[
        annotated_df$upos %in% pos_tags & 
        nchar(annotated_df$token) > 2 &  # Filter out short words
        !grepl("[^[:alpha:]]", annotated_df$token) &  # Keep only alphabetic words
        !annotated_df$token %in% all_stopwords &  # Remove stopwords
        word_freq[annotated_df$token] >= min_word_freq &  # Minimum frequency
        word_freq[annotated_df$token] <= freq_threshold  # Maximum frequency
      ]
      
      # Lemmatize the filtered tokens
      lemmatized_tokens <- lemmatize_words(filtered_tokens)
      
      # Validate words against dictionary
      valid_words <- hunspell_check(lemmatized_tokens)
      valid_tokens <- lemmatized_tokens[valid_words]
      
      # Calculate the percentage of nouns (including proper nouns)
      total_tokens <- length(annotated_df$token)
      noun_percentage <- (length(filtered_tokens) / total_tokens) * 100
      
      # Check if at least min_nouns% of the words are nouns
      if (noun_percentage < min_nouns) {
        return(list(
          file = basename(f),
          status = "skipped",
          reason = paste("Less than", min_nouns, "% nouns"),
          word_count = total_tokens,
          noun_percentage = noun_percentage
        ))
      }
      
      # Join filtered tokens back into a string
      filtered_txt <- paste(valid_tokens, collapse = " ")
      
      # Write output
      base_name <- tools::file_path_sans_ext(basename(f))
      out_name <- paste0(base_name, "_filtered.txt")
      out_path <- if (rewrite) file.path(dir_in, out_name) else file.path(dir_filtered, out_name)
      writeLines(filtered_txt, out_path, useBytes = TRUE)
      
      # Return success result
      return(list(
        file = basename(f),
        status = "processed",
        word_count = total_tokens,
        noun_percentage = noun_percentage,
        valid_words = length(valid_tokens),  # Add count of valid words
        named_entities_removed = if(remove_named_entities) length(entities) else 0,  # Count of removed named entities
        low_freq_words_removed = sum(word_freq < min_word_freq),  # Count of low frequency words removed
        high_freq_words_removed = sum(word_freq > freq_threshold)  # Count of high frequency words removed
      ))
    }, error = function(e) {
      return(list(
        file = basename(f),
        status = "error",
        error = e$message
      ))
    })
  })
  
  # Print summary after processing
  cat("\nProcessing Summary:\n")
  cat("-----------------\n")
  for (result in results) {
    if (result$status == "processed") {
      cat(sprintf("✓ %s: %d words, %.1f%% nouns, %d valid words%s%s%s\n", 
                 result$file, 
                 result$word_count, 
                 result$noun_percentage, 
                 result$valid_words,
                 if(result$named_entities_removed > 0) 
                   sprintf(", %d named entities removed", result$named_entities_removed) 
                 else "",
                 if(result$low_freq_words_removed > 0)
                   sprintf(", %d low frequency words removed", result$low_freq_words_removed)
                 else "",
                 if(result$high_freq_words_removed > 0)
                   sprintf(", %d high frequency words removed", result$high_freq_words_removed)
                 else ""))
    } else if (result$status == "skipped") {
      cat(sprintf("✗ %s: %s\n", result$file, result$reason))
    } else {
      cat(sprintf("! %s: Error - %s\n", result$file, result$error))
    }
  }
  
  message("\nDone. Filtered files written ",
          if (rewrite) "in-place." else "to the 'r_filtered/' folder.")
}

# Example usage:
filter_words_in_txt(
  dir_in  = "/Users/ja_nnik/speedboat_reviews/jannik/data/raw_txt",
  rewrite = FALSE,     # writes into subfolder of dir_in
  language = "en",     # remove English stop words
  min_words = 0,       # set min. words needed
  min_nouns = 0.1,     # set pct nouns
  pos_tags = c("NOUN", "PROPN"),  # include both common and proper nouns
  remove_named_entities = TRUE,  # remove named entities
  min_word_freq = 2,   # minimum word frequency
  max_word_freq_pct = 0.1  # maximum word frequency as percentage of total words
)
