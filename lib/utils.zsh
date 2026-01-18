# lib/utils.zsh - Utility functions

# =============================================================================
# Browser Management
# =============================================================================

# close_browsers - Quit all common browser applications
close_browsers() {
    local browsers=(
        "Google Chrome"
        "Safari"
        "Firefox"
        "Microsoft Edge"
        "Brave Browser"
        "Arc"
        "Opera"
        "Vivaldi"
    )

    local closed=0
    for browser in "${browsers[@]}"; do
        if pgrep -xq "$browser" 2>/dev/null; then
            osascript -e "tell application \"$browser\" to quit" 2>/dev/null && {
                echo "Closed: $browser"
                ((closed++))
            }
        fi
    done

    if (( closed == 0 )); then
        echo "No browsers were running."
    else
        echo "Closed $closed browser(s)."
    fi
}

# =============================================================================
# Configuration Management
# =============================================================================

# zb-init - Create example configuration file
zb-init() {
    # Create config directory if it doesn't exist
    if [[ ! -d "$ZSH_BOOKMARKS_CONFIG_DIR" ]]; then
        mkdir -p "$ZSH_BOOKMARKS_CONFIG_DIR"
        echo "Created config directory: $ZSH_BOOKMARKS_CONFIG_DIR"
    fi

    # Check if config already exists
    if [[ -f "$ZSH_BOOKMARKS_CONFIG" ]]; then
        echo "Config file already exists: $ZSH_BOOKMARKS_CONFIG"
        echo -n "Overwrite? (y/N): "
        read -r confirm
        if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
            echo "Aborted."
            return 0
        fi
    fi

    # Copy example config
    local example_config="${ZSH_BOOKMARKS_DIR}/config/bookmarks.conf.example"
    if [[ -f "$example_config" ]]; then
        cp "$example_config" "$ZSH_BOOKMARKS_CONFIG"
        echo "Created config file: $ZSH_BOOKMARKS_CONFIG"
        echo ""
        echo "Edit your bookmarks with: zb-edit"
        echo "Then reload with: zb-reload"
    else
        echo "Error: Example config not found: $example_config" >&2
        return 1
    fi
}

# zb-edit - Open config file in editor
zb-edit() {
    local editor="${EDITOR:-vim}"

    if [[ ! -f "$ZSH_BOOKMARKS_CONFIG" ]]; then
        echo "Config file not found: $ZSH_BOOKMARKS_CONFIG"
        echo -n "Create it now? (Y/n): "
        read -r confirm
        if [[ "$confirm" == "n" || "$confirm" == "N" ]]; then
            return 0
        fi
        zb-init || return 1
    fi

    "$editor" "$ZSH_BOOKMARKS_CONFIG"

    echo ""
    echo -n "Reload configuration? (Y/n): "
    read -r reload
    if [[ "$reload" != "n" && "$reload" != "N" ]]; then
        zb-reload
    fi
}

# zb-reload - Reload configuration from file
zb-reload() {
    _zb_load_config
    local count=${#_ZB_ORDER[@]}
    echo "Reloaded $count bookmark(s) from: $ZSH_BOOKMARKS_CONFIG"
}

# =============================================================================
# Information Commands
# =============================================================================

# zb-list - List all configured bookmarks
zb-list() {
    if [[ ${#_ZB_ORDER[@]} -eq 0 ]]; then
        echo "No bookmarks configured."
        echo "Run 'zb-init' to create an example configuration."
        return 0
    fi

    echo ""
    echo "=== Configured Bookmarks ==="
    echo ""

    local name
    for name in "${_ZB_ORDER[@]}"; do
        local desc="${_ZB_DESCRIPTIONS[$name]}"
        local url="${_ZB_URLS[$name]}"
        local type="bookmark"
        local extra=""

        if [[ -n "${_ZB_GROUPS[$name]}" ]]; then
            type="group"
            extra=" -> ${_ZB_GROUPS[$name]}"
        elif [[ -n "${_ZB_CHROME_PROFILES[$name]}" ]]; then
            type="chrome"
            extra=" [${_ZB_CHROME_PROFILES[$name]}]"
        fi

        printf "  %-20s %-10s %s\n" "$name" "[$type]" "$desc"
        if [[ -n "$url" ]]; then
            printf "  %-20s            %s%s\n" "" "$url" "$extra"
        elif [[ -n "$extra" ]]; then
            printf "  %-20s           %s\n" "" "$extra"
        fi
        echo ""
    done

    echo "Total: ${#_ZB_ORDER[@]} bookmark(s)"
    echo ""
    echo "Config file: $ZSH_BOOKMARKS_CONFIG"
}

# zb-help - Show help information
zb-help() {
    cat <<'EOF'

zsh-bookmarks - A bookmark system for your terminal

COMMANDS:
  zb                 Open interactive bookmark menu
  zb <name>          Open a bookmark directly by name
  zb-list            List all configured bookmarks
  zb-edit            Edit configuration file
  zb-reload          Reload configuration
  zb-init            Create example configuration
  zb-help            Show this help message
  close_browsers     Quit all running browsers

CONFIGURATION:
  Config file: $ZSH_BOOKMARKS_CONFIG
  (Default: ~/.config/zsh-bookmarks/bookmarks.conf)

  Available DSL commands in config:
    bookmark <name> <url> [description]
    bookmark_chrome <name> <profile> <url> [description]
    bookmark_group <name> <bookmarks> [description]

EXAMPLES:
  # Simple bookmark
  bookmark github "https://github.com" "GitHub"

  # Chrome profile bookmark
  bookmark_chrome work_mail "Profile 1" "https://mail.google.com" "Work Gmail"

  # Bookmark group (opens multiple bookmarks)
  bookmark_group morning "github,slack,calendar" "Morning routine"

CHROME PROFILES:
  To find your Chrome profile names, check:
    ~/Library/Application Support/Google/Chrome/

  Common profiles: "Default", "Profile 1", "Profile 2", etc.

ENVIRONMENT VARIABLES:
  ZSH_BOOKMARKS_CONFIG       Path to config file
  ZSH_BOOKMARKS_BROWSER      Default browser app name
  ZSH_BOOKMARKS_CHROME_APP   Path to Chrome.app
  ZSH_BOOKMARKS_FZF_OPTS     fzf options for menu

EOF
}
