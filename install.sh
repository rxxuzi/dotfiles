#!/usr/bin/env bash
# -----------------------------------------------------------------------------
#  install.sh - Dotfiles installer (non-destructive)
#  Appends to existing ~/.bashrc. Never overwrites user config.
#  Author  : github.com/rxxuzi
#  License : CC0
# -----------------------------------------------------------------------------

set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
export DOTFILES_DIR="$DOTFILES"

echo '  _       _  __    _    '
echo ' | |_   _| |/ /__ / \   '
echo ' | | | | | '"'"' // _` |  '
echo ' | | |_| | . \ (_| |  '
echo ' |_|\__,_|_|\_\__,_|  '
echo "  Dotfiles Installer v$(cat "$DOTFILES/VERSION")"
echo ""

link_file() {
    local src="$1" dst="$2"
    [ -L "$dst" ] && rm "$dst"
    [ -f "$dst" ] && { echo "[BACK]  $dst → ${dst}.bak"; mv "$dst" "${dst}.bak"; }
    ln -sf "$src" "$dst"
    echo "[LINK]  $dst"
}

# === 1. Directories ===
echo "=== Directories ==="
mkdir -p "$HOME/.vim/colors" "$HOME/.vim/undodir" "$DOTFILES/vim/colors" "$DOTFILES/bin"
echo "[OK]    Ready"
echo ""

# === 2. Shell (append to existing .bashrc) ===
echo "=== Shell ==="
MARKER="# === Luka Dotfiles ==="
if grep -Fq "dotfiles/bashrc/luka.bash" "$HOME/.bashrc" 2>/dev/null; then
    echo "[SKIP]  Already in ~/.bashrc"
else
    {
        echo ""
        echo "$MARKER"
        echo 'source "$HOME/dotfiles/bashrc/luka.bash"'
    } >> "$HOME/.bashrc"
    echo "[ADD]   Appended to ~/.bashrc"
fi
echo ""

# === 3. Symlinks ===
echo "=== Symlinks ==="
link_file "$DOTFILES/vim/.vimrc" "$HOME/.vimrc"
[ -f "$DOTFILES/config/.gitconfig" ]       && link_file "$DOTFILES/config/.gitconfig" "$HOME/.gitconfig"
[ -f "$DOTFILES/config/.gitignore_global" ] && link_file "$DOTFILES/config/.gitignore_global" "$HOME/.gitignore_global"
[ -f "$DOTFILES/config/.tmux.conf" ]       && link_file "$DOTFILES/config/.tmux.conf" "$HOME/.tmux.conf"
echo ""

# === Scripts ===
echo "=== Scripts ==="
if [ -d "$DOTFILES/scripts" ]; then
    for script in "$DOTFILES/scripts"/*.py; do
        [ ! -f "$script" ] && continue
        name=$(basename "$script" .py)
        chmod +x "$script"
        ln -sf "$script" "$DOTFILES/bin/$name"
        echo "[LINK]  $name → scripts/$(basename "$script")"
    done
fi

# === 4. luka command ===
echo "=== luka command ==="
chmod +x "$DOTFILES/luka/luka.sh"
ln -sf "$DOTFILES/luka/luka.sh" "$DOTFILES/bin/luka"
echo "[OK]    luka → bin/luka"
echo ""

# === 5. Generate Vim colorschemes ===
echo "=== Vim colorschemes ==="
if command -v python3 &>/dev/null && [ -f "$DOTFILES/vim/base.vim" ]; then
    cd "$DOTFILES/vim"
    python3 generate.py --all 2>/dev/null || echo "[WARN]  Some generations had issues"
    for f in "$DOTFILES/vim/colors"/*.vim; do
        [ ! -f "$f" ] && continue
        link_file "$f" "$HOME/.vim/colors/$(basename "$f")"
    done
else
    echo "[SKIP]  python3 or base.vim not found"
fi
echo ""

# === 6. Defaults ===
echo "=== Defaults ==="
if [ ! -f "$DOTFILES/.current_theme" ]; then
    echo "origin" > "$DOTFILES/.current_theme"
    echo "[OK]    Theme: origin"
else
    echo "[SKIP]  Theme: $(cat "$DOTFILES/.current_theme")"
fi
echo ""

# === Done ===
echo "=========================================="
echo "  Done! v$(cat "$DOTFILES/VERSION")"
echo "=========================================="
echo ""
echo "  source ~/.bashrc        apply config"
echo "  luka color list          see themes"
echo "  luka color set akari     apply theme"
echo "  luka version --check     check updates"
echo ""
