default:
    @just --list

# Build the complete site from its saved results.
render:
    quarto render

# Serve the guide locally.
preview port="4377":
    quarto preview --host 127.0.0.1 --port {{port}} --no-browser --render all

# Run the 100-start searches and save the three model families.
fit-mixtures:
    Rscript -e 'targets::tar_make(callr_function = NULL)'
