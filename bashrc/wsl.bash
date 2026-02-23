# =============================================================================
#  luka wsl.bash
#  WSL-specific configuration
#  Author  : github.com/rxxuzi
# =============================================================================
_is_wsl=0
[ -f /proc/sys/fs/binfmt_misc/WSLInterop ] && _is_wsl=1
[ -n "${WSL_DISTRO_NAME:-}" ] && _is_wsl=1
grep -qi microsoft /proc/version 2>/dev/null && _is_wsl=1
[ "$_is_wsl" -eq 0 ] && unset _is_wsl && return
unset _is_wsl

_win_user=""
_win_user=$(/mnt/c/Windows/System32/cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r\n') || true

if [ -z "$_win_user" ] || [ ! -d "/mnt/c/Users/$_win_user" ]; then
    for _d in /mnt/c/Users/*/Desktop; do
        _d="${_d%/Desktop}"
        _name="${_d##*/}"
        case "$_name" in
            Public|Default|"Default User"|"All Users") continue ;;
            *) _win_user="$_name"; break ;;
        esac
    done
fi

if [ -n "$_win_user" ] && [ -d "/mnt/c/Users/$_win_user" ]; then
    export W="/mnt/c/Users/$_win_user"
    alias win='cd $W'
    alias desktop='cd $W/Desktop'
    alias downloads='cd $W/Downloads'
    alias documents='cd $W/Documents'
    explore() { explorer.exe "$(wslpath -w "${1:-.}")" 2>/dev/null; }
fi
unset _win_user _d _name