# lib/core.zsh - DSL functions and bookmark opening logic

# =============================================================================
# DSL Functions (used in config file)
# =============================================================================

# bookmark <name> <url> [description]
# Define a simple bookmark that opens in the default browser
bookmark() {
    local name="$1"
    local url="$2"
    local description="${3:-$name}"

    if [[ -z "$name" || -z "$url" ]]; then
        echo "Error: bookmark requires name and url" >&2
        return 1
    fi

    _ZB_URLS[$name]="$url"
    _ZB_DESCRIPTIONS[$name]="$description"
    _ZB_ORDER+=("$name")
}

# bookmark_chrome <name> <profile> <url> [description]
# Define a bookmark that opens in a specific Chrome profile
bookmark_chrome() {
    local name="$1"
    local profile="$2"
    local url="$3"
    local description="${4:-$name}"

    if [[ -z "$name" || -z "$profile" || -z "$url" ]]; then
        echo "Error: bookmark_chrome requires name, profile, and url" >&2
        return 1
    fi

    _ZB_URLS[$name]="$url"
    _ZB_DESCRIPTIONS[$name]="$description"
    _ZB_CHROME_PROFILES[$name]="$profile"
    _ZB_ORDER+=("$name")
}

# bookmark_group <name> <bookmarks> [description]
# Define a group that opens multiple bookmarks at once
# <bookmarks> is a comma-separated list of bookmark names
bookmark_group() {
    local name="$1"
    local bookmarks="$2"
    local description="${3:-$name}"

    if [[ -z "$name" || -z "$bookmarks" ]]; then
        echo "Error: bookmark_group requires name and bookmarks list" >&2
        return 1
    fi

    _ZB_GROUPS[$name]="$bookmarks"
    _ZB_DESCRIPTIONS[$name]="$description"
    _ZB_ORDER+=("$name")
}

# =============================================================================
# Configuration Loading
# =============================================================================

# _zb_load_config - Load or reload the configuration file
_zb_load_config() {
    # Clear existing data
    _ZB_URLS=()
    _ZB_DESCRIPTIONS=()
    _ZB_CHROME_PROFILES=()
    _ZB_GROUPS=()
    _ZB_ORDER=()

    if [[ ! -f "$ZSH_BOOKMARKS_CONFIG" ]]; then
        echo "Warning: Config file not found: $ZSH_BOOKMARKS_CONFIG" >&2
        echo "Run 'zb-init' to create an example configuration." >&2
        return 1
    fi

    # Source the config file (it uses our DSL functions)
    source "$ZSH_BOOKMARKS_CONFIG"
}

# =============================================================================
# Bookmark Opening
# =============================================================================

# _zb_open_url <url> [chrome_profile]
# Open a single URL, optionally in a specific Chrome profile
_zb_open_url() {
    local url="$1"
    local profile="$2"

    if [[ -n "$profile" ]]; then
        # Open in specific Chrome profile
        open -na "$ZSH_BOOKMARKS_CHROME_APP" --args --profile-directory="$profile" "$url"
    elif [[ -n "$ZSH_BOOKMARKS_BROWSER" ]]; then
        # Open in specified browser
        open -a "$ZSH_BOOKMARKS_BROWSER" "$url"
    else
        # Open in default browser
        open "$url"
    fi
}

# _zb_open <name>
# Open a bookmark or group by name
_zb_open() {
    local name="$1"

    if [[ -z "$name" ]]; then
        echo "Error: No bookmark name provided" >&2
        return 1
    fi

    # Check if it's a group
    if [[ -n "${_ZB_GROUPS[$name]}" ]]; then
        local bookmarks="${_ZB_GROUPS[$name]}"
        local bookmark_list=(${(s:,:)bookmarks})

        for bookmark in "${bookmark_list[@]}"; do
            # Trim whitespace
            bookmark="${bookmark// /}"
            if [[ -n "${_ZB_URLS[$bookmark]}" ]]; then
                _zb_open_url "${_ZB_URLS[$bookmark]}" "${_ZB_CHROME_PROFILES[$bookmark]}"
            else
                echo "Warning: Bookmark '$bookmark' in group '$name' not found" >&2
            fi
        done
        return 0
    fi

    # Check if it's a regular bookmark
    if [[ -n "${_ZB_URLS[$name]}" ]]; then
        _zb_open_url "${_ZB_URLS[$name]}" "${_ZB_CHROME_PROFILES[$name]}"
        return 0
    fi

    echo "Error: Bookmark '$name' not found" >&2
    echo "Run 'zb-list' to see available bookmarks." >&2
    return 1
}

# =============================================================================
# Main Command
# =============================================================================

# zb [name]
# Main user command - opens menu if no name provided, otherwise opens bookmark
zb() {
    if [[ $# -eq 0 ]]; then
        # No arguments - show interactive menu
        _zb_menu
    else
        # Argument provided - open bookmark directly
        _zb_open "$1"
    fi
}
