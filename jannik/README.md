# Speedboat Reviews Text Processing

This directory contains scripts and data for processing speedboat review texts, with implementations in both Python and R.

## Directory Structure

```
jannik/
├── data/
│   ├── raw_pdf/     # Original PDF files
│   ├── raw_txt/     # Converted text files
│   └── sorted/      # Processed and sorted text files
├── script_py/       # Python scripts for text processing
└── script_R/        # R scripts for text processing
```

## Data Processing Pipeline

1. **PDF to Text Conversion**
   - Python script: `script_py/pdf_to_txt.py`
   - Converts PDF files to text format
   - Output stored in `data/raw_txt/`

2. **Text Processing**
   - Python implementation: `script_py/process_txt_nltk.py`
     - Uses NLTK for text processing
     - Includes lemmatization, POS tagging, and named entity recognition
   - R implementation: `script_R/pos.R`
     - Uses udpipe for POS tagging
     - Includes basic text filtering and noun extraction

3. **Word Sorting**
   - Python scripts:
     - `script_py/sort_words_alpha.py`: Alphabetical sorting
     - `script_py/sort_words_nalpha.py`: Non-alphabetical sorting
   - Output stored in `data/sorted/`

## Requirements

### Python
- See `script_py/requirements.txt` for Python dependencies
- Main packages: NLTK, tqdm

### R
- Required packages:
  - tm
  - udpipe
  - textstem (for lemmatization)

## Usage

1. First, convert PDFs to text:
```bash
python script_py/pdf_to_txt.py
```

2. Process the text files using either Python or R:
```bash
# Python version
python script_py/process_txt_nltk.py

# R version
Rscript script_R/pos.R
```

3. Sort the processed words:
```bash
python script_py/sort_words_alpha.py
# or
python script_py/sort_words_nalpha.py
```

## Notes

- The Python and R implementations have slightly different features:
  - Python version includes named entity recognition and WordNet validation
  - R version focuses on POS tagging and basic filtering
- Both implementations can be used depending on specific needs
- Output files are stored in separate directories to avoid overwriting 
