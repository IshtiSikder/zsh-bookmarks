# zsh-bookmarks.plugin.zsh - Main entry point for zsh-bookmarks plugin
# A generalizable bookmark system for zsh with fzf integration

# =============================================================================
# Configuration Variables (can be overridden before sourcing)
# =============================================================================

# Plugin directory (auto-detected)
: ${ZSH_BOOKMARKS_DIR:=${0:A:h}}

# User configuration directory
: ${ZSH_BOOKMARKS_CONFIG_DIR:=${XDG_CONFIG_HOME:-$HOME/.config}/zsh-bookmarks}

# Configuration file path
: ${ZSH_BOOKMARKS_CONFIG:=$ZSH_BOOKMARKS_CONFIG_DIR/bookmarks.conf}

# Default browser (empty = system default)
: ${ZSH_BOOKMARKS_BROWSER:=}

# Chrome application path
: ${ZSH_BOOKMARKS_CHROME_APP:="/Applications/Google Chrome.app"}

# fzf options for the menu (note: avoid special chars in prompt)
: ${ZSH_BOOKMARKS_FZF_OPTS:="--height=50% --reverse --border"}

# =============================================================================
# Feature Detection
# =============================================================================

# Check if fzf is available
if (( $+commands[fzf] )); then
    ZSH_BOOKMARKS_HAS_FZF=1
else
    ZSH_BOOKMARKS_HAS_FZF=0
fi

# =============================================================================
# Data Structures
# =============================================================================

# Initialize associative arrays for bookmark storage
typeset -gA _ZB_URLS          # bookmark_name -> URL
typeset -gA _ZB_DESCRIPTIONS  # bookmark_name -> description
typeset -gA _ZB_CHROME_PROFILES  # bookmark_name -> Chrome profile
typeset -gA _ZB_GROUPS        # group_name -> comma-separated bookmark names
typeset -ga _ZB_ORDER         # Ordered list of bookmark names (for menu display)

# =============================================================================
# Source Library Files
# =============================================================================

source "${ZSH_BOOKMARKS_DIR}/lib/core.zsh"
source "${ZSH_BOOKMARKS_DIR}/lib/menu.zsh"
source "${ZSH_BOOKMARKS_DIR}/lib/utils.zsh"

# =============================================================================
# Auto-load Configuration
# =============================================================================

# Load config if it exists
if [[ -f "$ZSH_BOOKMARKS_CONFIG" ]]; then
    _zb_load_config
fi
