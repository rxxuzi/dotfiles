#!/usr/bin/env bash
# -----------------------------------------------------------------------------
#  at.bash - A function named '@' for managing PATH entries.
#  Persistent additions (++=) write to path.local (gitignored).
#  Author  : github.com/rxxuzi
#  License : CC0
# -----------------------------------------------------------------------------

function @ {
    print_usage() {
        echo "Usage:"
        echo "  @ +=  <path> [...]    Add path(s) temporarily"
        echo "  @ ++= <path> [...]    Add path(s) persistently (→ path.local)"
        echo "  @ -=  <path> [...]    Remove path(s)"
        echo "  @ !                   Remove duplicates"
        echo "  @ list                List all PATH entries"
        echo "  @ check               Find broken entries"
        echo "  @ find <cmd>          Locate command in PATH"
        echo "  @ help                Show this help"
    }

    if [ $# -lt 1 ]; then
        print_usage; unset -f print_usage; return 1
    fi

    local action="$1"; shift

    # Persistent writes go to path.local (gitignored = no conflicts on pull)
    local persist_file="${DOTFILES_DIR:-$HOME/dotfiles}/bashrc/path.local"

    # realpath fallback
    if ! command -v realpath &>/dev/null; then
        realpath() {
            if [ -d "$1" ]; then (cd "$1" && pwd)
            else local d; d=$(dirname "$1"); (cd "$d" && echo "$(pwd)/$(basename "$1")"); fi
        }
    fi

    case "$action" in
        "+="|"add")
            [ $# -lt 1 ] && echo "Error: No path." && print_usage && unset -f print_usage && return 1
            for p in "$@"; do
                local abs; abs=$(realpath "$p")
                if echo ":$PATH:" | grep -q ":$abs:"; then
                    echo "[SKIP]  Already in PATH: $abs"
                else
                    export PATH="$PATH:$abs"
                    echo "[ADD]   Temporary: $abs"
                fi
            done ;;

        "++="|"addp")
            [ $# -lt 1 ] && echo "Error: No path." && print_usage && unset -f print_usage && return 1
            for p in "$@"; do
                local abs; abs=$(realpath "$p")
                if echo ":$PATH:" | grep -q ":$abs:"; then
                    echo "[SKIP]  Already in PATH: $abs"
                else
                    export PATH="$PATH:$abs"
                    echo "[ADD]   Temporary: $abs"
                fi
                touch "$persist_file"
                if grep -Fxq "export PATH=\"\$PATH:$abs\"" "$persist_file" 2>/dev/null; then
                    echo "[INFO]  Already in path.local: $abs"
                else
                    echo "export PATH=\"\$PATH:$abs\"  # Added by @ ++=" >> "$persist_file"
                    echo "[SAVE]  Persistent → path.local: $abs"
                fi
            done ;;

        "-="|"remove"|"del")
            [ $# -lt 1 ] && echo "Error: No path." && print_usage && unset -f print_usage && return 1
            for p in "$@"; do
                local abs; abs=$(realpath "$p")
                local new; new=$(echo "$PATH" | tr ':' '\n' | grep -v "^$abs\$" | paste -sd ':' -)
                if [ "$new" = "$PATH" ]; then
                    echo "[SKIP]  Not in PATH: $abs"
                else
                    PATH="$new"; export PATH
                    echo "[DEL]   Removed: $abs"
                fi
                if [ -f "$persist_file" ] && grep -Fq "$abs" "$persist_file"; then
                    sed -i "\|$abs|d" "$persist_file"
                    echo "[SAVE]  Removed from path.local: $abs"
                fi
            done ;;

        "!")
            local old="$PATH"
            PATH=$(echo "$PATH" | tr ':' '\n' | awk '!seen[$0]++' | paste -sd ':' -)
            export PATH
            [ "$PATH" = "$old" ] && echo "[INFO]  No duplicates." || echo "[CLEAN] Duplicates removed." ;;

        "list"|"-l")
            echo "PATH Entries:"
            IFS=':' read -ra ADDR <<< "$PATH"
            for i in "${!ADDR[@]}"; do
                printf "  %d. %s\n" $((i+1)) "${ADDR[i]}"
            done ;;

        "check"|"verify")
            echo "Checking PATH:"
            local found=0
            IFS=':' read -ra ADDR <<< "$PATH"
            for p in "${ADDR[@]}"; do
                [ ! -d "$p" ] && echo "  [BROKEN] $p" && found=1
            done
            [ $found -eq 0 ] && echo "  All valid!" ;;

        "find"|"search")
            [ $# -lt 1 ] && echo "Usage: @ find <cmd>" && unset -f print_usage && return 1
            which "$1" 2>/dev/null || echo "Not found: $1" ;;

        "help"|"--help"|"-h"|"?")
            print_usage ;;

        *) echo "Unknown: $action"; print_usage; unset -f print_usage; return 1 ;;
    esac
    unset -f print_usage 2>/dev/null
}
