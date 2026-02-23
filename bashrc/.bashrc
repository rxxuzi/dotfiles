# =============================================================================
#  luka bashrc
#  Author  : github.com/rxxuzi
# =============================================================================

export LUKA_SOURCED=1
export TERM=xterm-256color
export COLORTERM=truecolor
export DOTFILES_DIR="$HOME/dotfiles"

# Module loading
LUKA_BASHRC="$DOTFILES_DIR/bashrc"

source "$LUKA_BASHRC/path.bash"        # PATH定義 + @ 関数
source "$LUKA_BASHRC/colors.bash"      # fg() と色定義
source "$LUKA_BASHRC/prompt.bash"      # プロンプト設定（colors後に読む）
source "$LUKA_BASHRC/aliases.bash"     # エイリアス
source "$LUKA_BASHRC/functions.bash"   # 便利関数

# luka bash end
