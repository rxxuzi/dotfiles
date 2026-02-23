#!/usr/bin/env bash
# luka - Lukas Utilities Kit Assistant
# Author  : github.com/rxxuzi
# License : CC0

set -uo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
LUKA_CMD_DIR="$DOTFILES_DIR/luka/commands"
LUKA_RAW="https://raw.githubusercontent.com/rxxuzi/dotfiles/main/VERSION"

_version() { cat "$DOTFILES_DIR/VERSION" 2>/dev/null || echo "unknown"; }

_usage() {
    cat <<'HELP'
luka - dotfiles manager

Usage: luka <command> [args]

Theme:
  color list                 List palettes
  color set <n|name>         Apply to prompt + vim
  color set <n> --prompt     Prompt only
  color set <n> --vim        Vim only
  color show                 Current theme details
  color gen [name]           Generate .vim colorschemes
  color new <name>           Create new palette

Prompt:
  prompt list                Show all styles
  prompt <1-7|name>          Set prompt style
  prompt show                Current style

Vim:
  vim color set <n>          Vim colorscheme only
  vim conf                   Edit .vimrc

System:
  version [-c|--check]      Show / check for updates
  pull                       Update from GitHub
  refresh                    Rebuild links + regenerate
  setup                      Run installer
  help                       Show this help
HELP
    echo ""
    echo "luka $(_version)"
    echo "Report bugs to: https://github.com/rxxuzi/dotfiles/issues"
}

# ---------------------------------------------------------------------------
#  luka version
# ---------------------------------------------------------------------------
cmd_version() {
    local local_ver; local_ver=$(_version)
    echo "luka $local_ver"

    case "${1:-}" in
        -c|--check)
            local remote_ver
            remote_ver=$(curl -sf "$LUKA_RAW" 2>/dev/null | tr -d '[:space:]')
            if [ -z "$remote_ver" ]; then
                echo "warning: could not reach remote" >&2
            elif [ "$remote_ver" = "$local_ver" ]; then
                echo "up to date"
            else
                echo "update available: $remote_ver (current: $local_ver)"
                echo "run 'luka pull' to update"
            fi ;;
    esac
}

# ---------------------------------------------------------------------------
#  luka refresh - rebuild symlinks + regenerate
# ---------------------------------------------------------------------------
cmd_refresh() {
    echo "refreshing dotfiles..."

    # scripts/ -> bin/ symlinks
    if [ -d "$DOTFILES_DIR/scripts" ]; then
        for script in "$DOTFILES_DIR/scripts"/*.py; do
            [ ! -f "$script" ] && continue
            local name; name=$(basename "$script" .py)
            chmod +x "$script"
            ln -sf "$script" "$DOTFILES_DIR/bin/$name"
            echo "  link  $name -> scripts/$(basename "$script")"
        done
    fi

    # luka command
    chmod +x "$DOTFILES_DIR/luka/luka.sh"
    ln -sf "$DOTFILES_DIR/luka/luka.sh" "$DOTFILES_DIR/bin/luka"
    echo "  link  luka -> luka/luka.sh"

    # vim colorschemes
    if command -v python3 &>/dev/null && [ -f "$DOTFILES_DIR/vim/base.vim" ]; then
        echo "  regenerating colorschemes..."
        cd "$DOTFILES_DIR/vim" && python3 generate.py --all \
            --palette "$DOTFILES_DIR/palette" 2>/dev/null
        mkdir -p "$HOME/.vim/colors"
        for f in "$DOTFILES_DIR/vim/colors"/*.vim; do
            [ ! -f "$f" ] && continue
            ln -sf "$f" "$HOME/.vim/colors/$(basename "$f")"
        done
    fi

    echo "done. run 'reload' to apply."
}

# ---------------------------------------------------------------------------
#  luka pull
# ---------------------------------------------------------------------------
cmd_pull() {
    cd "$DOTFILES_DIR" || { echo "error: $DOTFILES_DIR not found" >&2; exit 1; }

    local local_ver; local_ver=$(_version)
    local stashed=0

    if ! git diff --quiet 2>/dev/null; then
        echo "stashing local changes..."
        git diff --name-only
        git stash && stashed=1
    fi

    echo "pulling..."
    if git pull --rebase origin main; then
        echo "$local_ver -> $(_version)"
    else
        echo "error: pull failed" >&2
        [ $stashed -eq 1 ] && git stash pop
        exit 1
    fi

    [ $stashed -eq 1 ] && {
        echo "restoring local changes..."
        git stash pop || echo "warning: conflict in stash" >&2
    }

    # Auto refresh
    echo ""
    cmd_refresh
}

# ---------------------------------------------------------------------------
#  luka color
# ---------------------------------------------------------------------------
cmd_color() {
    source "$LUKA_CMD_DIR/color.sh"

    # luka color 2 -> luka color set 2 (shortcut)
    if [[ "${1:-}" =~ ^[0-9]+$ ]] || [ -f "$DOTFILES_DIR/palette/${1:-}.json" ] 2>/dev/null; then
        luka_color set "$@"
    else
        luka_color "$@"
    fi
}

# ---------------------------------------------------------------------------
#  luka prompt
# ---------------------------------------------------------------------------
cmd_prompt() {
    source "$LUKA_CMD_DIR/prompt.sh"
    luka_prompt "$@"
}

# ---------------------------------------------------------------------------
#  Dispatch
# ---------------------------------------------------------------------------
case "${1:-}" in
    color|theme)        shift; cmd_color "$@" ;;
    prompt)             shift; cmd_prompt "$@" ;;
    version|-v)         shift; cmd_version "$@" ;;
    pull|update|-u)     cmd_pull ;;
    refresh|-r)         cmd_refresh ;;
    setup)              bash "$DOTFILES_DIR/install.sh" ;;
    help|--help|-h)     _usage ;;
    "")                 _usage ;;
    *)                  echo "luka: unknown command '$1'" >&2
                        echo "run 'luka help' for usage" >&2
                        exit 1 ;;
esac