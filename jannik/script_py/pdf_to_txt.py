import os
from PyPDF2 import PdfReader
from tqdm import tqdm

def convert_pdf_to_txt(input_folder, output_folder):
    # Create output folder if it doesn't exist
    os.makedirs(output_folder, exist_ok=True)
    
    # List all PDF files in the input folder
    pdf_files = [f for f in os.listdir(input_folder) if f.endswith('.pdf')]
    
    # Process each PDF file
    for pdf_file in tqdm(pdf_files, desc='Converting PDFs to TXT'):
        input_path = os.path.join(input_folder, pdf_file)
        output_path = os.path.join(output_folder, pdf_file.replace('.pdf', '.txt'))
        
        try:
            # Open the PDF file
            with open(input_path, 'rb') as file:
                reader = PdfReader(file)
                text = ""
                
                # Extract text from each page
                for page in reader.pages:
                    text += page.extract_text() + "\n"
                
                # Write the extracted text to a TXT file
                with open(output_path, 'w', encoding='utf-8') as txt_file:
                    txt_file.write(text)
                
                print(f"Converted {pdf_file} to {output_path}")
        except Exception as e:
            print(f"Error converting {pdf_file}: {e}")

# run script
input_folder = '../data/raw_pdf/'
output_folder = '../data/raw_txt/'

convert_pdf_to_txt(input_folder, output_folder)