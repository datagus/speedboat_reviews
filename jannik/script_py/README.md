# PDF Processing Scripts

This directory contains scripts for processing PDF files through various stages of text extraction and analysis.

## Setup

1. Create a new virtual environment in this directory:
```bash
python -m venv venv
```

2. Activate the virtual environment:
```bash
source venv/bin/activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Download required NLTK data:
```python
python -c "import nltk; nltk.download('punkt'); nltk.download('averaged_perceptron_tagger'); nltk.download('stopwords'); nltk.download('maxent_ne_chunker'); nltk.download('words'); nltk.download('wordnet')"
```

## Scripts in this Directory

1. `pdf_to_txt.py`: Converts PDF files to text files
   - Input: PDF files from `../data/raw/`
   - Output: Text files to `../data/processed/pdf_to_txt/`

2. `process_txt_nltk.py`: Processes text files using NLTK
   - Input: Text files from `../data/processed/pdf_to_txt/`
   - Output: Filtered text to `../data/processed/pdf_to_txt/nltk_filtered/`

3. `sort_words_alpha.py`: Sorts words alphabetically
   - Input: Filtered text files from `../data/processed/pdf_to_txt/nltk_filtered/`
   - Output: Alphabetically sorted words to the same directory

4. `sort_words_nalpha.py`: Writes words to rows without sorting
   - Input: Filtered text files from `../data/processed/pdf_to_txt/nltk_filtered/`
   - Output: Words in rows to the same directory

## Usage

Run the scripts in this order:

1. First, run `pdf_to_txt.py` to convert PDFs to text
2. Then, run `process_txt_nltk.py` to process the text files
3. Finally, run either `sort_words_alpha.py` or `sort_words_nalpha.py` depending on your needs

Note: Make sure the input and output directories exist before running the scripts. 