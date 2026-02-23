# =============================================================================
#  luka path.bash
#  PATH definitions (git managed). Machine-specific → path.local (gitignored)
#  Author  : github.com/rxxuzi
# =============================================================================

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# Base PATH
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# Common user tools
[ -d "$HOME/.local/bin" ]   && export PATH="$PATH:$HOME/.local/bin"
[ -d "$HOME/.cargo/bin" ]   && export PATH="$PATH:$HOME/.cargo/bin"
[ -d "$HOME/go/bin" ]       && export PATH="$PATH:$HOME/go/bin"

# dotfiles bin (luka command)
[ -d "$DOTFILES_DIR/bin" ]  && export PATH="$PATH:$DOTFILES_DIR/bin"

# @ function (PATH utility)
source "$DOTFILES_DIR/bashrc/at.bash"
