#!/bin/zsh
setopt extendedglob # for (#i), ^, ~, etc.
setopt nullglob     # for safe globbing under set -e

# Icon Installation Script
#
# Purpose:
#   This script installs generated icon sets from the output directory to the
#   user's local icon theme directory. It copies icons to the appropriate size
#   directories in the hicolor icon theme and updates the icon cache.
#
# Usage:
#   ./install_icons.sh [--verbose]
#
#   --verbose: Enable debug logging
#   Optional: Set LOG_FILE environment variable to enable logging to a file.
#   Example: LOG_FILE=icon_install.log ./install_icons.sh
#
# Requirements:
#   - Zsh shell
#   - Generated icons in the 'output' directory (from generate_icons.sh)
#
# Output Structure:
# ❯ tree ~/.local/share/icons/hicolor
# ~/.local/share/icons/hicolor
# ├── 128x128
# │   └── apps
# │       └── application-logo.png
# ├── 16x16
# │   └── apps
# │       └── application-logo.png
# ├── 24x24
# │   └── apps
# │       └── application-logo.png
# ├── 256x256
# │   └── apps
# │       └── application-logo.png
# ├── 32x32
# │   └── apps
# │       └── application-logo.png
# ├── 48x48
# │   └── apps
# │       └── application-logo.png
# ├── 64x64
# │   └── apps
# │       └── application-logo.png
# └── icon-theme.cache
#
#
# Exit Codes:
#   0: Success
#   1: Error (missing source directory, copy failures, etc.)

set -euo pipefail # Exit on error, undefined vars, pipe failures

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/output"

# Constants
readonly TARGET_BASE="${HOME}/.local/share/icons/hicolor"
readonly THEME_NAME="hicolor"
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
    if [[ -n "${LOG_FILE:-}" ]]; then echo "${timestamp} ERROR: $1" >>"$LOG_FILE"; fi
}

log_warning() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${YELLOW}WARNING: $1${NC}" >&2
    if [[ -n "${LOG_FILE:-}" ]]; then echo "${timestamp} WARNING: $1" >>"$LOG_FILE"; fi
}

log_success() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${GREEN}SUCCESS: $1${NC}"
    if [[ -n "${LOG_FILE:-}" ]]; then echo "${timestamp} SUCCESS: $1" >>"$LOG_FILE"; fi
}

log_info() {
    set +e
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} ${GREEN}INFO: $1${NC}"
    if [[ -n "${LOG_FILE:-}" ]]; then echo "${timestamp} INFO: $1" >>"$LOG_FILE"; fi
}

log_debug() {
    if [[ "$VERBOSE" == "true" ]]; then
        local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
        echo -e "${timestamp} ${GREEN}DEBUG: $1${NC}"
        [[ -n "${LOG_FILE:-}" ]] && echo "${timestamp} DEBUG: $1" >>"$LOG_FILE" || true
    fi
}

# Validate that source directory exists and contains icons
validate_source() {
    if [[ ! -d "$SOURCE_DIR" ]]; then
        log_error "Source directory '$SOURCE_DIR' does not exist. Run generate_icons.sh first."
        exit 1
    fi
    local size_dirs=("$SOURCE_DIR"/*/)
    if [[ ${#size_dirs[@]} -eq 0 ]]; then
        log_error "No size directories found in '$SOURCE_DIR'. Run generate_icons.sh first."
        exit 1
    fi
    # Check if at least one size directory has icons (broader pattern)
    local has_icons=false
    local total_files=0
    for size_dir in "${size_dirs[@]}"; do
        if [[ -d "$size_dir" ]]; then
            local size_name="${size_dir:t}"
            local icon_count=$(find "$size_dir" -maxdepth 1 -type f \( -iname "*.png" -o -iname "*.svg" -o -iname "*.xpm" -o -iname "*.ico" -o -iname "*.jpg" -o -iname "*.jpeg" \) 2>/dev/null | wc -l)
            ((total_files += icon_count))
            if [[ $icon_count -gt 0 ]]; then
                log_debug "Found $icon_count icon(s) in $size_name/"
                has_icons=true
            else
                log_warning "No icons found in $size_name/ (check naming/extensions)"
            fi
        fi
    done
    if [[ "$has_icons" != true ]]; then
        log_error "No icon files found anywhere in '$SOURCE_DIR'. Run generate_icons.sh first."
        exit 1
    fi
    log_info "Validation passed: $total_files total icon(s) across ${#size_dirs[@]} sizes."
}

# Function to get list of size directories
# Sets: SIZE_DIRS array
get_size_dirs() {
    SIZE_DIRS=("$SOURCE_DIR"/*/)
}

# Function to create target directories
create_target_dirs() {
    mkdir -p "$TARGET_BASE"
    local size_dir
    for size_dir in "${SIZE_DIRS[@]}"; do
        if [[ -d "$size_dir" ]]; then
            local size_name="${size_dir:t}"
            log_debug "Creating $TARGET_BASE/$size_name/apps"
            mkdir -p "$TARGET_BASE/$size_name/apps"
        fi
    done
}

# Function to install icons for a specific size
# Arguments: size_directory_path
install_icons_for_size() {
    local size_dir="$1"
    local size_name="${size_dir:t}"
    local target_dir="$TARGET_BASE/$size_name/apps"
    log_debug "target_dir=$target_dir"
    log_info "Installing icons for size $size_name..."

    typeset -i copied_count=0

    # Use zsh globbing for case-insensitive matching
    for icon_file in "$size_dir"*.png "$size_dir"*.svg "$size_dir"*.xpm "$size_dir"*.jpg "$size_dir"*.jpeg "$size_dir"*.ico; do
        [[ -f "$icon_file" ]] || continue
        log_debug "Copying $icon_file to $target_dir/"
        cp -fv "$icon_file" "$target_dir/"
        ((copied_count++))
    done

    if ((copied_count > 0)); then
        log_info "Copied $copied_count icon(s) to $target_dir/"
    else
        log_warning "No supported icon files found in $size_dir/"
    fi
}

# Function to update icon cache
update_icon_cache() {
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        log_info "Updating icon cache for $THEME_NAME theme..."
        if gtk-update-icon-cache -f "$TARGET_BASE" 2>/dev/null; then
            log_success "Icon cache updated successfully."
        else
            log_warning "Failed to update icon cache, but icons may still work."
        fi
    else
        log_warning "gtk-update-icon-cache not found. Icon cache not updated."
        log_info "You may need to restart applications or run 'gtk-update-icon-cache $TARGET_BASE' manually."
    fi
}

# Main execution
main() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --verbose)
                VERBOSE=true
                shift
                ;;
            *)
                log_error "Unknown option: $1"
                log_error "Usage: $0 [--verbose]"
                exit 1
                ;;
        esac
    done

    log_info "Starting icon installation..."

    validate_source
    get_size_dirs
    create_target_dirs

    local size_dir
    for size_dir in "${SIZE_DIRS[@]}"; do
        if [[ -d "$size_dir" ]]; then
            install_icons_for_size "$size_dir"
        fi
    done

    update_icon_cache

    log_success "Icons installed successfully to $TARGET_BASE/"
    log_info "Icons are now available in the local project directory."
}

# Run main function
main "$@"
