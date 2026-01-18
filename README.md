# zsh-bookmarks

A lightweight, configurable bookmark system for zsh on macOS. Define your favorite URLs in a simple config file and access them via terminal commands or an interactive fzf menu.

## Features

- Simple shell-based configuration (no external dependencies)
- Interactive fzf menu with fallback to numbered menu
- Chrome profile support for multi-account workflows
- Bookmark groups to open multiple URLs at once
- Zero dependencies (fzf optional but recommended)

## Installation

### One-liner install

```bash
curl -fsSL https://raw.githubusercontent.com/USERNAME/zsh-bookmarks/main/install.sh | bash
```

### Manual installation

```bash
git clone https://github.com/USERNAME/zsh-bookmarks.git ~/.zsh-bookmarks
~/.zsh-bookmarks/install.sh
```

### Restart your shell

```bash
source ~/.zshrc
```

## Quick Start

1. **Initialize your config:**
   ```bash
   zb-init
   ```

2. **Edit your bookmarks:**
   ```bash
   zb-edit
   ```

3. **Open the interactive menu:**
   ```bash
   zb
   ```

4. **Or open a bookmark directly:**
   ```bash
   zb github
   ```

## Commands

| Command | Description |
|---------|-------------|
| `zb` | Open interactive bookmark menu |
| `zb <name>` | Open a bookmark by name |
| `zb-list` | List all configured bookmarks |
| `zb-edit` | Edit config file in your editor |
| `zb-reload` | Reload configuration |
| `zb-init` | Create example configuration |
| `zb-help` | Show help information |
| `close_browsers` | Quit all running browsers |

## Configuration

Bookmarks are defined in `~/.config/zsh-bookmarks/bookmarks.conf` using a simple shell DSL.

### Simple Bookmarks

Open URLs in your default browser:

```bash
bookmark github "https://github.com/" "GitHub"
bookmark gmail "https://mail.google.com/" "Gmail"
bookmark docs "https://devdocs.io/" "DevDocs"
```

### Chrome Profile Bookmarks

Open URLs in a specific Chrome profile (great for work/personal separation):

```bash
bookmark_chrome work_gmail "Profile 1" "https://mail.google.com/" "Work Gmail"
bookmark_chrome personal_gmail "Default" "https://mail.google.com/" "Personal Gmail"
```

### Bookmark Groups

Open multiple bookmarks at once:

```bash
bookmark_group morning "gmail,calendar,github" "Morning routine"
bookmark_group social "reddit,youtube,twitter" "Social media sites"
```

## Finding Chrome Profile Names

To find your Chrome profile directory names:

```bash
ls ~/Library/Application\ Support/Google/Chrome/ | grep -E "^(Default|Profile)"
```

Common profile names:
- `Default` - First/main profile
- `Profile 1` - Second profile
- `Profile 2` - Third profile

## Environment Variables

Customize behavior with these variables (set before sourcing the plugin):

| Variable | Default | Description |
|----------|---------|-------------|
| `ZSH_BOOKMARKS_CONFIG` | `~/.config/zsh-bookmarks/bookmarks.conf` | Config file path |
| `ZSH_BOOKMARKS_BROWSER` | *(system default)* | Browser app name |
| `ZSH_BOOKMARKS_CHROME_APP` | `/Applications/Google Chrome.app` | Chrome app path |
| `ZSH_BOOKMARKS_FZF_OPTS` | `--height=50% --reverse --border` | fzf options |

Example:

```bash
# In .zshrc, before sourcing the plugin
export ZSH_BOOKMARKS_BROWSER="Firefox"
export ZSH_BOOKMARKS_FZF_OPTS="--height=40% --reverse --border --prompt='Open > '"
source ~/.zsh-bookmarks/zsh-bookmarks.plugin.zsh
```

## Optional Dependencies

- **fzf** - Enables the interactive fuzzy-finder menu. Without fzf, a simple numbered menu is used.

```bash
brew install fzf
```

## Uninstallation

```bash
~/.zsh-bookmarks/uninstall.sh
```

Or manually:

```bash
# Remove from .zshrc (delete the source line)
# Then remove the directories:
rm -rf ~/.zsh-bookmarks
rm -rf ~/.config/zsh-bookmarks  # Optional: removes your config
```

## File Structure

```
~/.zsh-bookmarks/
├── zsh-bookmarks.plugin.zsh   # Main plugin entry point
├── lib/
│   ├── core.zsh               # DSL functions & bookmark opening
│   ├── menu.zsh               # fzf/fallback menu
│   └── utils.zsh              # Utility functions
└── config/
    └── bookmarks.conf.example # Example configuration

~/.config/zsh-bookmarks/
└── bookmarks.conf             # Your personal configuration
```

## License

MIT License - see [LICENSE](LICENSE) file.
