#!/bin/bash
# =============================================================================
# zsh-bookmarks uninstaller
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Installation paths
INSTALL_DIR="${HOME}/.zsh-bookmarks"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh-bookmarks"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}                     zsh-bookmarks uninstaller                            ${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Step 1: Remove source line from .zshrc
echo -e "${YELLOW}[1/3]${NC} Removing from .zshrc..."

if [[ -f "$ZSHRC" ]]; then
    # Create backup
    cp "$ZSHRC" "${ZSHRC}.backup"

    # Remove zsh-bookmarks lines
    grep -v "zsh-bookmarks" "$ZSHRC" > "${ZSHRC}.tmp" && mv "${ZSHRC}.tmp" "$ZSHRC"

    echo -e "${GREEN}  ✓ Removed from .zshrc (backup: ${ZSHRC}.backup)${NC}"
else
    echo -e "${YELLOW}  ○ .zshrc not found${NC}"
fi

# Step 2: Remove installation directory
echo -e "${YELLOW}[2/3]${NC} Removing plugin files..."

if [[ -d "$INSTALL_DIR" ]]; then
    rm -rf "$INSTALL_DIR"
    echo -e "${GREEN}  ✓ Removed: $INSTALL_DIR${NC}"
else
    echo -e "${YELLOW}  ○ Installation directory not found${NC}"
fi

# Step 3: Ask about config directory
echo -e "${YELLOW}[3/3]${NC} Configuration files..."

if [[ -d "$CONFIG_DIR" ]]; then
    echo -e "  Config directory found: ${BLUE}$CONFIG_DIR${NC}"
    echo -n "  Remove configuration files? (y/N): "
    read -r confirm

    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        rm -rf "$CONFIG_DIR"
        echo -e "${GREEN}  ✓ Removed configuration${NC}"
    else
        echo -e "${GREEN}  ✓ Configuration preserved${NC}"
    fi
else
    echo -e "${YELLOW}  ○ No configuration directory found${NC}"
fi

# Done!
echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}                     Uninstall complete!                                  ${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "  Restart your terminal to complete the removal."
echo ""
