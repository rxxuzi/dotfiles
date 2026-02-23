# =============================================================================
#  luka aliases.bash
#  Shared aliases (git managed). Machine-specific → aliases.local
#  Author  : github.com/rxxuzi
# =============================================================================

# --- Basic ---
alias ls='ls --color=auto'
alias ip='ip --color=auto'
alias ll='ls --human-readable --size -1 -S --classify -la --color=auto'
alias la='ls -A'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias diff='diff --color=auto'

# --- Navigation ---
alias 'cd..'='cd ..'
alias '..'='cd ..'
alias '...'='cd ../..'

# --- Safety ---
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# --- Directory ---
alias mkdir='mkdir -pv'
alias cls='clear'

# --- System ---
alias whatsup='service --status-all'
alias ports='netstat -tulanp'
alias meminfo='free -m -l -t'
alias psmem='ps auxf | sort -nr -k 4'
alias pscpu='ps auxf | sort -nr -k 3'
alias usage='du -ch | grep total'
alias totalusage='df -hl --total | grep total'
alias psg='ps aux | grep -v grep | grep -i'

# --- Network ---
alias myip='curl ifconfig.me'
alias ping='ping -c 5'

# --- Utility ---
alias reload='unset LUKA_SOURCED; source ~/.bashrc'
alias revenv='source venv/bin/activate'
alias py='python3'
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias path='echo -e ${PATH//:/\\n}'
alias biggest='du -sh * | sort -rh | head -10'
alias '?'='f() { ls -lh "$1" && file "$1"; }; f'
