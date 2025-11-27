# Icon Generation and Installation Makefile

.PHONY: all generate install clean

# Default target: generate and install icons
all: install

# Generate icons from input images
generate:
	./generate_icons.sh

# Install generated icons to system icon theme
install: generate
	./install_icons.sh

# Clean up generated files
clean:
	rm -rf output/
