#!/bin/bash
# =============================================================================
# zsh-bookmarks installer
# =============================================================================
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/USERNAME/zsh-bookmarks/main/install.sh | bash
#
# Or clone and run locally:
#   git clone https://github.com/USERNAME/zsh-bookmarks.git
#   cd zsh-bookmarks && ./install.sh
#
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
REPO_URL="https://github.com/USERNAME/zsh-bookmarks.git"

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}                     zsh-bookmarks installer                              ${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check for zsh
if ! command -v zsh &> /dev/null; then
    echo -e "${RED}Error: zsh is not installed.${NC}"
    exit 1
fi

# Check for git
if ! command -v git &> /dev/null; then
    echo -e "${RED}Error: git is not installed.${NC}"
    exit 1
fi

# Step 1: Clone or update repository
echo -e "${YELLOW}[1/4]${NC} Installing zsh-bookmarks..."

if [[ -d "$INSTALL_DIR" ]]; then
    echo "  Updating existing installation..."
    cd "$INSTALL_DIR"
    git pull --quiet origin main 2>/dev/null || git pull --quiet origin master 2>/dev/null || {
        echo -e "${YELLOW}  Warning: Could not update. Using existing files.${NC}"
    }
else
    echo "  Cloning repository..."
    # Check if we're running from a local clone
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [[ -f "${SCRIPT_DIR}/zsh-bookmarks.plugin.zsh" ]]; then
        echo "  Copying from local directory..."
        mkdir -p "$INSTALL_DIR"
        cp -r "${SCRIPT_DIR}"/* "$INSTALL_DIR/"
    else
        git clone --quiet "$REPO_URL" "$INSTALL_DIR" 2>/dev/null || {
            echo -e "${RED}Error: Could not clone repository.${NC}"
            echo -e "${YELLOW}Tip: You can install manually by cloning the repo and running install.sh locally.${NC}"
            exit 1
        }
    fi
fi

echo -e "${GREEN}  ✓ Plugin installed to: $INSTALL_DIR${NC}"

# Step 2: Create config directory
echo -e "${YELLOW}[2/4]${NC} Setting up configuration..."

mkdir -p "$CONFIG_DIR"

if [[ ! -f "${CONFIG_DIR}/bookmarks.conf" ]]; then
    cp "${INSTALL_DIR}/config/bookmarks.conf.example" "${CONFIG_DIR}/bookmarks.conf"
    echo -e "${GREEN}  ✓ Created example config: ${CONFIG_DIR}/bookmarks.conf${NC}"
else
    echo -e "${GREEN}  ✓ Config already exists (preserved)${NC}"
fi

# Step 3: Add source line to .zshrc
echo -e "${YELLOW}[3/4]${NC} Configuring shell..."

SOURCE_LINE="source \"${INSTALL_DIR}/zsh-bookmarks.plugin.zsh\""

if [[ -f "$ZSHRC" ]] && grep -qF "zsh-bookmarks" "$ZSHRC"; then
    echo -e "${GREEN}  ✓ Already configured in .zshrc${NC}"
else
    echo "" >> "$ZSHRC"
    echo "# zsh-bookmarks plugin" >> "$ZSHRC"
    echo "$SOURCE_LINE" >> "$ZSHRC"
    echo -e "${GREEN}  ✓ Added to .zshrc${NC}"
fi

# Step 4: Check for optional dependencies
echo -e "${YELLOW}[4/4]${NC} Checking optional dependencies..."

if command -v fzf &> /dev/null; then
    echo -e "${GREEN}  ✓ fzf found - interactive menu enabled${NC}"
else
    echo -e "${YELLOW}  ○ fzf not found - will use numbered menu fallback${NC}"
    echo -e "    Install fzf for a better experience: brew install fzf"
fi

# Done!
echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}                     Installation complete!                               ${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "  To get started:"
echo ""
echo "    1. Restart your terminal or run: source ~/.zshrc"
echo "    2. Edit your bookmarks: zb-edit"
echo "    3. Open the menu: zb"
echo ""
echo "  Quick commands:"
echo "    zb              Open bookmark menu"
echo "    zb <name>       Open bookmark directly"
echo "    zb-list         List all bookmarks"
echo "    zb-help         Show help"
echo ""
echo -e "  Config file: ${BLUE}${CONFIG_DIR}/bookmarks.conf${NC}"
echo ""
