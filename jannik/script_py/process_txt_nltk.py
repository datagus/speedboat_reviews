import os
from tqdm import tqdm
import nltk
from nltk.tokenize import word_tokenize
from nltk.corpus import stopwords, words, wordnet
from nltk.stem import WordNetLemmatizer
from nltk import pos_tag, ne_chunk

# Download necessary NLTK data
nltk.download('punkt')
nltk.download('averaged_perceptron_tagger')
nltk.download('stopwords')
nltk.download('maxent_ne_chunker')
nltk.download('words')
nltk.download('wordnet')

def process_txt_files(input_folder, output_folder):
    # Create output folder if it doesn't exist
    os.makedirs(output_folder, exist_ok=True)
    
    # List all .txt files in the input folder
    txt_files = [f for f in os.listdir(input_folder) if f.endswith('.txt')]
    print(f"Found {len(txt_files)} .txt files in {input_folder}")
    
    # Process each text file
    for txt_file in tqdm(txt_files, desc='Processing TXT files'):
        try:
            # Read the text file
            with open(os.path.join(input_folder, txt_file), 'r', encoding='utf-8') as file:
                text = file.read()
            
            # Tokenize the text
            tokens = word_tokenize(text)
            
            # Perform part-of-speech tagging
            tagged_tokens = pos_tag(tokens)
            
            # Filter tokens based on part-of-speech and other criteria
            stop_words = set(stopwords.words('english'))
            additional_stopwords = {'et', 'al', 'etc', 'ie', 'ISSN', 'http', 'https'}
            stop_words.update(additional_stopwords)
            valid_words = set(lemma.name() for synset in wordnet.all_synsets() for lemma in synset.lemmas())
            lemmatizer = WordNetLemmatizer()
            
            filtered_tokens = []
            named_entities = set()
            for chunk in ne_chunk(tagged_tokens):
                if hasattr(chunk, 'label'):
                    named_entities.update(c[0] for c in chunk)
            
            for word, tag in tagged_tokens:
                word = lemmatizer.lemmatize(word.lower())
                if (word.isalpha() and len(word) > 2 and
                    tag == 'NN' and
                    word not in stop_words and
                    word not in named_entities and
                    word in valid_words):
                    filtered_tokens.append(word)
            
            # Join filtered tokens back into a string
            filtered_text = ' '.join(filtered_tokens)
            
            # Write the filtered text to a new file
            output_path = os.path.join(output_folder, txt_file.replace('.txt', '_filtered.txt'))
            with open(output_path, 'w', encoding='utf-8') as file:
                file.write(filtered_text)
            
            print(f"Processed {txt_file} and saved to {output_path}")
        except Exception as e:
            print(f"Error processing {txt_file}: {e}")

# run script
input_folder = '../data/raw_txt/'
output_folder = '../data/raw_txt/py_filtered/'

process_txt_files(input_folder, output_folder)