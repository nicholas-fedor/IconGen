# IconGen

IconGen is a set of shell scripts for generating and installing application icon sets from source images.
It automates the process of creating icons at multiple standard sizes and integrating them into your system's icon theme.

## Features

- **Automated Icon Generation**: Convert source images to multiple icon sizes (16x16, 24x24, 32x32, 48x48, 64x64, 128x128, 256x256)
- **Batch Processing**: Process all images in the `input` directory or specify individual files
- **System Integration**: Install generated icons to your local hicolor icon theme
- **Icon Cache Updates**: Automatically refresh the icon cache after installation
- **Comprehensive Logging**: Colored output with timestamps and optional file logging
- **Error Handling**: Robust validation and error reporting

## Prerequisites

- **Zsh**: Both scripts require Zsh shell
- **ImageMagick**: Required for `generate_icons.sh` (provides the `magick` command)
- **GTK Tools**: `gtk-update-icon-cache` for icon cache updates (optional, warnings shown if missing)

## Directory Structure

```text
IconGen/
├── input/           # Source images directory
│   └── *.png        # Input image files
├── output/          # Generated icons (created by generate_icons.sh)
│   ├── 16x16/       # 16x16 pixel icons
│   ├── 24x24/       # 24x24 pixel icons
│   └── ...          # Other sizes
├── generate_icons.sh # Icon generation script
├── install_icons.sh  # Icon installation script
└── README.md        # This documentation
```

## Scripts

### generate_icons.sh

Generates icon sets from input images at multiple predefined sizes using ImageMagick.

**Usage:**

```zsh
# Process all images in input directory
./generate_icons.sh

# Process specific image file
./generate_icons.sh path/to/image.png

# Enable logging to file
LOG_FILE=generation.log ./generate_icons.sh

# Enable verbose mode
./generate_icons.sh --verbose

# Enable verbose mode with logging to file
LOG_FILE=generation.log ./generate_icons.sh --verbose
```

**Requirements:**

- ImageMagick installed (`magick` command available)
- Input images in `input/` directory or specified file path
- Supported formats: PNG, JPEG, SVG, etc. (any format supported by ImageMagick)

**Output:**

- Creates `output/` directory with subdirectories for each size
- Generates PNG icons for each input image at all standard sizes
- Maintains original filename (without extension) for output files

### install_icons.sh

Installs generated icon sets to the user's local icon theme directory and updates the icon cache.

**Usage:**

```zsh
# Install icons to local theme
./install_icons.sh

# Enable logging to file
LOG_FILE=install.log ./install_icons.sh

# Enable verbose mode
./install_icons.sh --verbose

# Enable verbose mode with logging to file
LOG_FILE=install.log ./install_icons.sh --verbose
```

**Requirements:**

- Generated icons in `output/` directory (run `generate_icons.sh` first)
- GTK tools for cache updates (optional)

**Installation Location:**

- Icons installed to: `~/.local/share/icons/hicolor/`
- Integrates with the hicolor icon theme
- Updates icon cache automatically (if `gtk-update-icon-cache` available)

## Workflow

1. **Prepare Input Images**: Place source images in the `input/` directory
2. **Generate Icons**: Run `./generate_icons.sh` to create icon sets
3. **Install Icons**: Run `./install_icons.sh` to install to system theme
4. **Use Icons**: Icons are now available in applications that use the hicolor theme

## Examples

### Basic Usage

```zsh
# Generate icons from all images in input/
./generate_icons.sh

# Install the generated icons
./install_icons.sh
```

### Single File Processing

```zsh
# Generate icons for specific image
./generate_icons.sh input/my-app-icon.png

# Install
./install_icons.sh
```

### With Logging

```zsh
# Generate with log file
LOG_FILE=icon_gen.log ./generate_icons.sh

# Install with log file
LOG_FILE=icon_install.log ./install_icons.sh
```

## Troubleshooting

### Common Issues

#### "ImageMagick (magick command) is not installed"

- Install ImageMagick: `sudo apt install imagemagick` (Ubuntu/Debian), `brew install imagemagick` (macOS), `pacman -S imagemagick` (Arch Linux)

#### "Source directory 'output' does not exist"

- Run `generate_icons.sh` before `install_icons.sh`

#### "No input files found"

- Ensure images exist in `input/` directory
- Check file permissions

#### "gtk-update-icon-cache not found"

- Install GTK tools if needed (usually included with desktop environments)
- Icons will still work, cache just won't be updated automatically

### Exit Codes

- `0`: Success
- `1`: Error (validation failures, missing dependencies, etc.)

## Logging

Both scripts support optional file logging via the `LOG_FILE` environment variable:

```zsh
LOG_FILE=my_log.txt ./generate_icons.sh
```

Log files contain timestamps and log levels (INFO, WARNING, ERROR, SUCCESS, DEBUG) without color codes.

### Logging Levels

The scripts use the following logging levels:

- **ERROR**: Critical errors that prevent execution
- **WARNING**: Non-critical issues or potential problems
- **SUCCESS**: Successful completion of operations
- **INFO**: General information about script progress
- **DEBUG**: Detailed debugging information (only shown in verbose mode)

### Verbose Mode

Enable verbose mode using the `--verbose` flag to display debug-level messages and additional operational details:

```zsh
# Generate icons with verbose output
./generate_icons.sh --verbose

# Install icons with verbose output
./install_icons.sh --verbose

# Combine verbose mode with file logging
LOG_FILE=my_log.txt ./generate_icons.sh --verbose
```

Verbose mode provides additional details about the script's internal operations, which can be helpful for troubleshooting or understanding the process flow.

## Contributing

When modifying the scripts:

- Maintain Zsh compatibility
- Preserve error handling and logging patterns
- Update this README for any new features or changes
- Test with various image formats and sizes
