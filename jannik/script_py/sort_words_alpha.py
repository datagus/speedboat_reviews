import os

def sort_words_to_rows(input_folder, output_folder):
    # Create output folder if it doesn't exist
    os.makedirs(output_folder, exist_ok=True)
    
    # List all .txt files in the input folder
    txt_files = [f for f in os.listdir(input_folder) if f.endswith('.txt')]
    print(f"Found {len(txt_files)} .txt files in {input_folder}")  # Debug print
    
    # Process each text file
    for txt_file in txt_files:
        input_file = os.path.join(input_folder, txt_file)
        output_file = os.path.join(output_folder, txt_file.replace('.txt', '_alpha_sorted.txt'))
        
        try:
            # Read the input file
            with open(input_file, 'r', encoding='utf-8') as file:
                text = file.read()
            
            # Split the text into words
            words = text.split()
            print(f"Read {len(words)} words from {txt_file}")  # Debug print
            
            # Sort the words
            words.sort()
            
            # Write each word to a new line in the output file
            with open(output_file, 'w', encoding='utf-8') as file:
                for word in words:
                    file.write(word + '\n')
            
            print(f"Words sorted and written to {output_file}")  # Debug print
        except FileNotFoundError:
            print(f"Error: The file {input_file} was not found.")
        except Exception as e:
            print(f"An error occurred while processing {txt_file}: {e}")

# ------------------------------------------------------------
# run script with python output
# input_file = '../data/raw_txt/py_filtered/'
# output_file = '../data/sorted/alpha/py/'

# ------------------------------------------------------------
# run script with R output
input_file = '../data/raw_txt/r_filtered/'
output_file = '../data/sorted/alpha/r/'

sort_words_to_rows(input_file, output_file)