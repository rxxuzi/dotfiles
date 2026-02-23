# =============================================================================
#  luka.bash
#  Entry point for luka dotfiles.
#  Sourced from ~/.bashrc (one line appended by install.sh).
#  Author  : github.com/rxxuzi
# =============================================================================

export LUKA_SOURCED=1

export DOTFILES_DIR="$HOME/dotfiles"
export TERM=xterm-256color
export COLORTERM=truecolor

LUKA_BASHRC="$DOTFILES_DIR/bashrc"

# Load modules + local overrides (*.local is gitignored)
for _luka_mod in path colors git prompt aliases functions history wsl; do
    [ -f "$LUKA_BASHRC/${_luka_mod}.bash" ]  && source "$LUKA_BASHRC/${_luka_mod}.bash"
    [ -f "$LUKA_BASHRC/${_luka_mod}.local" ] && source "$LUKA_BASHRC/${_luka_mod}.local"
done
unset _luka_mod
