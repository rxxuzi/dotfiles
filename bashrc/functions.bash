# =============================================================================
#  luka functions.bash
#  Utility functions. Machine-specific → functions.local
#  Author  : github.com/rxxuzi
# =============================================================================

mkcd() { mkdir -p "$1" && cd "$1"; }
mkvenv() { python3 -m venv "$1" && source "$1/bin/activate"; }
histg() { history | grep "$1"; }
rmvim() { rm -f "$1" && vim "$1"; }

extract() {
    [ ! -f "$1" ] && echo "'$1' not found" && return 1
    case "$1" in
        *.tar.bz2) tar xjf "$1"   ;;
        *.tar.gz)  tar xzf "$1"   ;;
        *.tar.xz)  tar xJf "$1"   ;;
        *.bz2)     bunzip2 "$1"   ;;
        *.gz)      gunzip "$1"    ;;
        *.tar)     tar xf "$1"    ;;
        *.zip)     unzip "$1"     ;;
        *.7z)      7z x "$1"      ;;
        *)         echo "Unknown format: $1" ;;
    esac
}

archive() {
    [ $# -lt 2 ] && echo "Usage: archive <output> <files...>" && return 1
    local out="$1"; shift
    case "$out" in
        *.tar.gz)  tar czf "$out" "$@" ;;
        *.tar.bz2) tar cjf "$out" "$@" ;;
        *.tar.xz)  tar cJf "$out" "$@" ;;
        *.zip)     zip -r "$out" "$@"  ;;
        *)         echo "Unknown format: $out" ;;
    esac && echo "Created: $out"
}

wttr() { curl -s "wttr.in/${1:-Tokyo}?lang=ja"; }
cheat() { curl -s "cheat.sh/$1"; }

_cd_history=()
cd() { _cd_history+=("$PWD"); builtin cd "$@"; }
back() {
    local n=${1:-1}
    local idx=$(( ${#_cd_history[@]} - n ))
    if (( idx >= 0 )); then
        local target="${_cd_history[$idx]}"
        _cd_history=("${_cd_history[@]:0:$idx}")
        builtin cd "$target"
    else
        echo "Not enough history"
    fi
}

# r - replay recent commands
# r           最後のコマンドを再実行
# r 3         最後の3コマンドを順番に実行
# r -l 5      最後の5コマンドを確認（実行しない）
r() {
    local n="${1:-1}"

    # プレビューモード
    if [ "$1" = "-l" ] || [ "$1" = "--list" ]; then
        n="${2:-5}"
        echo "Last $n commands:"
        fc -ln -"$n" -1 | cat -n
        return
    fi

    # 履歴取得 → 実行
    local cmds
    cmds=$(fc -ln -"$n" -1)

    echo -e "\033[2m--- replay $n command(s) ---\033[0m"
    while IFS= read -r cmd; do
        cmd="${cmd#"${cmd%%[![:space:]]*}"}"  # trim
        [ -z "$cmd" ] && continue
        echo -e "\033[33m\$ $cmd\033[0m"
        eval "$cmd"
    done <<< "$cmds"
    echo -e "\033[2m--- done ---\033[0m"
}