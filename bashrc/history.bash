# =============================================================================
#  luka history.bash
#  Bash history enhancement. Loaded via luka.bash module loop.
#  Author  : github.com/rxxuzi
# =============================================================================

# 履歴サイズを大幅拡大 (デフォルト 500 → 50000)
HISTSIZE=50000
HISTFILESIZE=100000

# タイムスタンプを記録
HISTTIMEFORMAT="%F %T  "

# 重複コマンドを履歴に入れない
HISTCONTROL=ignoreboth:erasedups

# 無視するコマンド（短すぎる or 頻繁すぎる）
HISTIGNORE="ls:cd:cd ..:pwd:exit:clear:reload:bg:fg:history"

# コマンド実行ごとに即保存（端末クラッシュしても消えない）
shopt -s histappend
PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }history -a"

# 複数行コマンドを1行にまとめて保存
shopt -s cmdhist

# 履歴展開を確認してから実行 (!$ とか !! の安全対策)
shopt -s histverify