import os
import glob
import argparse

import streamlit as st

from pdf_text_extraction import process_file


def main():
    st.title("PDF Text Extraction")

    # Sidebar for configuration
    st.sidebar.header("Configuration")
    lemmatize = st.sidebar.checkbox(
        "Lemmatize",
        value=False,
        help="Reduce words to their base or dictionary form (e.g., 'running' → 'run').",
    )

    filter_tokens = st.sidebar.text_input(
        "Filter Words",
        value="et,al,etc,ie,ISSN,http,https",
        help="Comma-separated list of tokens to exclude from the output.",
    )
    valid_tokens = st.sidebar.text_input(
        "Valid Words",
        value="",
        help="Comma-separated list of tokens to explicitly include, everything else will be filtered out."
    )
    valid_tags = st.sidebar.text_input(
        "Valid Tags",
        value="NN,NNS,JJ",
        help="Comma-separated list of NLTK POS tags to include (e.g., NN for nouns, JJ for adjectives, VB for verbs)."
    )

    # Convert configuration input strings to sets
    filter_tokens_set = set(filter_tokens.split(",")
                            if filter_tokens else set())
    valid_tokens_set = set(valid_tokens.split(",")
                           if valid_tokens else set())
    valid_tags_set = set(valid_tags.split(",")
                         if valid_tags else set())

    # File upload (accepts multiple files)
    uploaded_files = st.file_uploader(
        "Upload PDF files",
        type=["pdf"],
        accept_multiple_files=True
    )

    # remove any artifacts
    artifacts = glob.glob("./temp*")
    if artifacts:
        for a in artifacts:
            os.remove(a)

    if uploaded_files:
        for uploaded_file in uploaded_files:
            st.write(f"Processing file: {uploaded_file.name}")
            # Save the uploaded file to a temporary location for processing
            temp_file_path = f"./temp_{uploaded_file.name}"
            with open(temp_file_path, "wb") as f:
                f.write(uploaded_file.getbuffer())

            # Process the file
            tokens = process_file(
                temp_file_path,
                additionalFilterTokens=filter_tokens_set,
                validTags=valid_tags_set,
                validTokens=valid_tokens_set,
                lemmatize=lemmatize
            )

            output_text = ' '.join(tokens)

            # Display the extracted text
            st.text_area(
                f"Extracted Text from {uploaded_file.name} ({len(tokens)} tokens total)",
                value=output_text,
                height=300
            )

            # Clean up the temporary file
            os.remove(temp_file_path)


if __name__ == "__main__":
    main()
