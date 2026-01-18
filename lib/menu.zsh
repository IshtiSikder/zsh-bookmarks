# lib/menu.zsh - Interactive menu functions

# =============================================================================
# Menu Generation Helpers
# =============================================================================

# _zb_get_menu_items - Generate menu items as "name: description" lines
_zb_get_menu_items() {
    local name
    for name in "${_ZB_ORDER[@]}"; do
        local desc="${_ZB_DESCRIPTIONS[$name]}"
        local type_indicator=""

        # Add type indicator
        if [[ -n "${_ZB_GROUPS[$name]}" ]]; then
            type_indicator="[group] "
        elif [[ -n "${_ZB_CHROME_PROFILES[$name]}" ]]; then
            type_indicator="[chrome] "
        fi

        echo "${name}: ${type_indicator}${desc}"
    done
}

# =============================================================================
# fzf Menu
# =============================================================================

# _zb_menu_fzf - Interactive menu using fzf
_zb_menu_fzf() {
    if [[ ${#_ZB_ORDER[@]} -eq 0 ]]; then
        echo "No bookmarks configured." >&2
        echo "Run 'zb-init' to create an example configuration." >&2
        return 1
    fi

    local selection
    selection=$(_zb_get_menu_items | fzf ${=ZSH_BOOKMARKS_FZF_OPTS})

    if [[ -n "$selection" ]]; then
        # Extract bookmark name (everything before the first colon)
        local name="${selection%%:*}"
        _zb_open "$name"
    fi
}

# =============================================================================
# Numbered Fallback Menu
# =============================================================================

# _zb_menu_numbered - Fallback menu without fzf
_zb_menu_numbered() {
    if [[ ${#_ZB_ORDER[@]} -eq 0 ]]; then
        echo "No bookmarks configured." >&2
        echo "Run 'zb-init' to create an example configuration." >&2
        return 1
    fi

    echo ""
    echo "=== Bookmarks ==="
    echo ""

    local i=1
    local name
    for name in "${_ZB_ORDER[@]}"; do
        local desc="${_ZB_DESCRIPTIONS[$name]}"
        local type_indicator=""

        if [[ -n "${_ZB_GROUPS[$name]}" ]]; then
            type_indicator=" [group]"
        elif [[ -n "${_ZB_CHROME_PROFILES[$name]}" ]]; then
            type_indicator=" [chrome]"
        fi

        printf "  %2d) %-20s %s%s\n" "$i" "$name" "$desc" "$type_indicator"
        ((i++))
    done

    echo ""
    echo -n "Enter number (or 'q' to quit): "
    read -r choice

    if [[ "$choice" == "q" || "$choice" == "Q" || -z "$choice" ]]; then
        return 0
    fi

    # Validate numeric input
    if ! [[ "$choice" =~ ^[0-9]+$ ]]; then
        echo "Invalid selection" >&2
        return 1
    fi

    if (( choice < 1 || choice > ${#_ZB_ORDER[@]} )); then
        echo "Invalid selection: out of range" >&2
        return 1
    fi

    local selected_name="${_ZB_ORDER[$choice]}"
    _zb_open "$selected_name"
}

# =============================================================================
# Menu Dispatcher
# =============================================================================

# _zb_menu - Show menu (fzf if available, otherwise numbered)
_zb_menu() {
    if (( ZSH_BOOKMARKS_HAS_FZF )); then
        _zb_menu_fzf
    else
        _zb_menu_numbered
    fi
}

# =============================================================================
# Backward Compatibility Alias
# =============================================================================

# bookmarks - Alias for the interactive menu
bookmarks() {
    _zb_menu
}

# menu - Direct command for interactive bookmark menu
menu() {
    _zb_menu
}
