#!/bin/bash
# Install script for macOS/Linux
# Registers the harness skill globally in the Antigravity configuration directory

set -e

# Define destination directories (check both common locations)
CONFIG_SKILLS_DIR="$HOME/.gemini/config/skills/harness"
ANTIGRAVITY_SKILLS_DIR="$HOME/.gemini/antigravity/skills/harness"

echo "Installing Antigravity Harness..."

# Source files (if running locally) or download them
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

install_to() {
    local target="$1"
    local parent
    parent=$(dirname "$target")
    
    if [ -d "$parent" ]; then
        echo "Installing to $target..."
        rm -rf "$target"
        mkdir -p "$target"
        
        if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/SKILL.md" ]; then
            # Copy local files
            cp -R "$SCRIPT_DIR"/* "$target/"
            rm -f "$target/install.ps1" "$target/install.sh"
        else
            # Download from GitHub
            TEMP_DIR=$(mktemp -d)
            git clone --depth 1 https://github.com/wududegw/antigravity-harness.git "$TEMP_DIR"
            cp -R "$TEMP_DIR"/* "$target/"
            rm -rf "$TEMP_DIR"
            rm -f "$target/install.ps1" "$target/install.sh"
        fi
    fi
}

install_to "$CONFIG_SKILLS_DIR"
install_to "$ANTIGRAVITY_SKILLS_DIR"

echo "Antigravity Harness installed successfully!"
echo "Restart your Antigravity agent to load the new skill."
