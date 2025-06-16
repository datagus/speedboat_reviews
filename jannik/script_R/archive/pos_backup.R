# This script does not do any lemmatization what so ever, just POS

# R-package/cleaning_txt_file.R

# --------------------------------
# to consider / comments
# re-name name of function (?)
# "Create output directory if not rewriting" --> delete? or leave option of overwriting
# "Check if the model file already exists" --> not dynamically, so if udpipe model ever changes to sth else, this is not working anymore
# "Check if at least 90% of the words are nouns" --> not dynamically
# Total words print does not match up with manually checking wordcount via Word; word counts less than R script
# "pos_tag" only considers Noun, not Nouns / Objects/Names; maybe sth like "pos_tag = c" and later in example c = ("NOUN", "PROPN")
# rename output folder to "filtered/"; now it is r_filtered due to comparison with python scripts
# --------------------------------
  
# Load required packages
library(tm)
library(udpipe)
library(pbapply)

# Set progress bar style
pboptions(style = 3)

filter_words_in_txt <- function(dir_in, pos_tag = "NOUN", rewrite = FALSE, language = "en", min_words, min_nouns) {
  # Load stopwords
  sw <- stopwords(kind = language)
  
  # Create output directory if not rewriting
  if (!rewrite) {
    dir_filtered <- file.path(dir_in, "r_filtered")
    if (!dir.exists(dir_filtered)) dir.create(dir_filtered)
  }
  
  # List all .txt files
  files <- list.files(path = dir_in, pattern = "\\.txt$", full.names = TRUE)
  
  # Process each file using pblapply (progress bar version of lapply)
  pblapply(files, function(f) {
    tryCatch({
      # Read and clean text
      txt_lines <- readLines(f, encoding = "UTF-8", warn = FALSE)
      txt <- paste(txt_lines, collapse = " ")
      
      # Check word count
      word_count <- length(unlist(strsplit(txt, split = "\\s+")))
      if (word_count < min_words) {
        message("Skipping file ", f, ": Less than ", min_words, " words.")
        return()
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
      
      # Filter tokens based on pos_tag
      filtered_tokens <- annotated_df$token[annotated_df$upos == pos_tag]
      
      # Calculate the percentage of nouns
      total_tokens <- length(annotated_df$token)
      noun_percentage <- (length(filtered_tokens) / total_tokens) * 100
      
      # Print the noun percentage and word count
      message("File: ", f)
      message("Total words: ", total_tokens)
      message("Noun percentage: ", round(noun_percentage, 2), "%")
      
      # Check if at least 90% of the words are nouns
      if (noun_percentage < min_nouns) {
        message("Skipping file ", f, ": Less than ", min_nouns, "% of words are nouns.")
        return()
      }
      
      # Join filtered tokens back into a string
      filtered_txt <- paste(filtered_tokens, collapse = " ")
      
      # Write output
      base_name <- tools::file_path_sans_ext(basename(f))
      out_name <- paste0(base_name, "_filtered.txt")
      out_path <- if (rewrite) file.path(dir_in, out_name) else file.path(dir_filtered, out_name)
      writeLines(filtered_txt, out_path, useBytes = TRUE)
    }, error = function(e) {
      message("Error processing file ", f, ": ", e$message)
    })
  })
  
  message("Done. Filtered files written ",
          if (rewrite) "in-place." else "to the 'r_filtered/' folder.")
}

# Example usage:
filter_words_in_txt(
  dir_in  = "/Users/ja_nnik/speedboat_reviews/jannik/data/raw_txt",
  rewrite = FALSE,     # writes into subfolder of dir_in
  language = "en",     # remove English stop words
  min_words = 0,       # set min. words needed
  min_nouns = 0.1      # set pct nouns
)
