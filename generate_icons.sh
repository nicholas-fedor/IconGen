#!/bin/zsh
setopt nullglob
#
# Icon Generation Script
#
# Purpose:
#   This script generates icon sets from input images at multiple predefined sizes.
#   It resizes images to standard icon dimensions and organizes them in a structured
#   output directory hierarchy suitable for application icon deployment.
#
# Usage:
#   ./generate_icons.sh [--verbose] [input_file]
#
#   --verbose: Enable debug logging
#   input_file: If provided, only that file is processed.
#   If no input_file is given, all files in the 'input' directory are processed.
#
#   Optional: Set LOG_FILE environment variable to enable logging to a file.
#   Example: LOG_FILE=icon_generation.log ./generate_icons.sh --verbose
#
# Requirements:
#   - ImageMagick (magick command must be available)
#   - Zsh shell
#
# Output Structure:
#   output/
#     16x16/
#       icon1.png
#       icon2.png
#     24x24/
#       ...
#     (and so on for all sizes)
#
# Exit Codes:
#   0: Success
#   1: Error (invalid input, missing dependencies, etc.)

set -euo pipefail # Exit on error, undefined vars, pipe failures

# Constants
readonly OUTPUT_DIR="output"
readonly INPUT_DIR="input"
readonly SIZES=(16 24 32 48 64 128 256)
VERBOSE=false

# Color codes for output
readonly RED='\033[0;31m'
readonly YELLOW='\033[1;33m'
readonly GREEN='\033[0;32m'
readonly NC='\033[0m' # No Color

# Logging functions with colors and timestamps
log_error() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${RED}ERROR: $1${NC}" >&2
    [[ -n "${LOG_FILE:-}" ]] && echo "${timestamp} ERROR: $1" >>"$LOG_FILE" || true
}

log_warning() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${YELLOW}WARNING: $1${NC}" >&2
    [[ -n "${LOG_FILE:-}" ]] && echo "${timestamp} WARNING: $1" >>"$LOG_FILE" || true
}

log_success() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${GREEN}SUCCESS: $1${NC}"
    [[ -n "${LOG_FILE:-}" ]] && echo "${timestamp} SUCCESS: $1" >>"$LOG_FILE" || true
}

log_info() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${GREEN}INFO: $1${NC}"
    [[ -n "${LOG_FILE:-}" ]] && echo "${timestamp} INFO: $1" >>"$LOG_FILE" || true
}

log_debug() {
    if [[ "$VERBOSE" == "true" ]]; then
        local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
        echo -e "${timestamp} ${GREEN}DEBUG: $1${NC}"
        [[ -n "${LOG_FILE:-}" ]] && echo "${timestamp} DEBUG: $1" >>"$LOG_FILE" || true
    fi
}

# Validate that ImageMagick is available
if ! command -v magick >/dev/null 2>&1; then
    log_error "ImageMagick (magick command) is not installed or not in PATH."
    exit 1
fi

# Function to validate if a file is a valid image
# Arguments: file_path
# Returns: 0 if valid, 1 if invalid
validate_image() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        log_error "Input file '$file' does not exist or is not a file."
        return 1
    fi
    if ! magick identify "$file" >/dev/null 2>&1; then
        log_error "Input file '$file' is not a valid image file."
        return 1
    fi
    return 0
}

# Function to get list of input files
# Arguments: none (uses script arguments)
# Sets: INPUT_FILES array
get_input_files() {
    if [[ -n "${1:-}" ]]; then
        # Single file mode
        if ! validate_image "$1"; then
            exit 1
        fi
        INPUT_FILES=("$1")
    else
        # Directory mode
        if [[ ! -d "$INPUT_DIR" ]]; then
            log_error "Input directory '$INPUT_DIR' does not exist."
            exit 1
        fi
        INPUT_FILES=("$INPUT_DIR"/*)
        if [[ ${#INPUT_FILES[@]} -eq 0 || (${#INPUT_FILES[@]} -eq 1 && ! -f "${INPUT_FILES[1]}") ]]; then
            log_error "No input files found in '$INPUT_DIR' directory."
            exit 1
        fi
    fi
}

# Function to create all necessary output directories
# Arguments: none
create_output_dirs() {
    local size
    for size in "${SIZES[@]}"; do
        mkdir -p "$OUTPUT_DIR/${size}x${size}"
    done
}

# Function to generate icons for a single input file
# Arguments: input_file_path
generate_icons_for_file() {
    local input_file="$1"
    local base_name="${input_file:t:r}" # Filename without extension (zsh specific)

    log_info "Starting processing of '$input_file'"

    # Skip if not a valid image (with warning)
    if ! magick identify "$input_file" >/dev/null 2>&1; then
        log_warning "Skipping '$input_file' as it is not a valid image file."
        return
    fi

    local size
    for size in "${SIZES[@]}"; do
        local output_path="$OUTPUT_DIR/${size}x${size}/${base_name}.png"
        if ! magick "$input_file" -resize "${size}x${size}" "$output_path"; then
            log_error "Failed to generate ${size}x${size} icon for '$input_file'."
            exit 1
        fi
        log_debug "Generated ${size}x${size} icon for '$input_file'"
    done

    log_debug "Completed processing of '$input_file'"
}

# Main execution
main() {
    local input_arg=""
    while [[ $# -gt 0 ]]; do
        case $1 in
            --verbose)
                VERBOSE=true
                shift
                ;;
            *)
                input_arg="$1"
                shift
                ;;
        esac
    done

    get_input_files "$input_arg"
    create_output_dirs

    local file
    for file in "${INPUT_FILES[@]}"; do
        if [[ -f "$file" ]]; then
            generate_icons_for_file "$file"
        fi
    done

    log_success "Icons generated successfully in $OUTPUT_DIR/"
}

# Run main function with script arguments
main "$@"
exit 0
