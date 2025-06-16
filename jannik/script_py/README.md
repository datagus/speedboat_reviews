# Python Scripts for Text Processing

This directory contains Python scripts for processing speedboat review texts, from PDF conversion to text processing and word sorting.

## Scripts Overview

### 1. PDF to Text Conversion
**File:** `pdf_to_txt.py`
- Converts PDF files to text format
- Uses PyPDF2 for PDF processing
- Input: PDF files from `../data/raw_pdf/`
- Output: Text files in `../data/raw_txt/`

### 2. Text Processing
**File:** `process_txt_nltk.py`
- Processes text files using NLTK
- Features:
  - Tokenization
  - Part-of-speech tagging
  - Named entity recognition
  - Lemmatization
  - Stopword removal
  - Word validation using WordNet
- Input: Text files from `../data/raw_txt/`
- Output: Processed text files in `../data/raw_txt/py_filtered/`

### 3. Word Sorting
**File:** `sort_words_alpha.py`
- Sorts words alphabetically
- Input: Processed text files
- Output: Sorted files in `../data/sorted/`

**File:** `sort_words_nalpha.py`
- Sorts words non-alphabetically
- Input: Processed text files
- Output: Sorted files in `../data/sorted/`

## Requirements

Install required packages using:
```bash
pip install -r requirements.txt
```

Required packages:
- PyPDF2 >= 3.0.0
- tqdm >= 4.65.0
- nltk >= 3.8.1

## Usage

1. **Convert PDFs to Text**
```bash
python pdf_to_txt.py
```

2. **Process Text Files**
```bash
python process_txt_nltk.py
```

3. **Sort Words**
```bash
# For alphabetical sorting
python sort_words_alpha.py

# For non-alphabetical sorting
python sort_words_nalpha.py
```

## Processing Pipeline

1. PDF files are first converted to text format
2. Text files are processed using NLTK:
   - Words are tokenized and tagged
   - Named entities are identified and removed
   - Words are lemmatized
   - Stopwords and invalid words are filtered out
3. Processed text is sorted according to specified criteria

## Notes

- All scripts use relative paths, so they should be run from this directory
- The scripts create necessary output directories if they don't exist
- Progress bars are shown for long-running operations
- Error handling is implemented for file operations
- Output files are named with appropriate suffixes to indicate processing stage 
