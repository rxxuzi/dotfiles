#!/usr/bin/env bash
# -----------------------------------------------------------------------------
#  luka prompt - Prompt style management
#  Author  : github.com/rxxuzi
#  License : CC0
# -----------------------------------------------------------------------------

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
PROMPT_FILE="$DOTFILES_DIR/.current_prompt"

PROMPT_NAMES=(
    [1]="twoline"
    [2]="oneline"
    [3]="arrow"
    [4]="minimal"
    [5]="classic"
    [6]="tokyo"
    [7]="maximum"
)

PROMPT_PREVIEWS=(
    [1]="Kali two-line     ┌──(user)-[~/path] (branch)  └─\$"
    [2]="simple one-line   user:~/path (branch) \$"
    [3]="Pure/Starship     ~/path (branch)  ❯ (green/red)"
    [4]="path only         ~/path \$"
    [5]="traditional       user@host:~/path (branch) \$"
    [6]="Starship-like     project on git branch via lang  ❯"
    [7]="full info         ┌─[✓ 0]─[user]─[~/path]─(branch)  └─\$"
)

_max_style=${#PROMPT_NAMES[@]}

luka_prompt() {
    local action="${1:-list}"
    shift 2>/dev/null

    _resolve_style() {
        local target="$1"
        if [[ "$target" =~ ^[0-9]+$ ]]; then
            echo "$target"
            return
        fi
        for i in $(seq 1 $_max_style); do
            [ "${PROMPT_NAMES[$i]}" = "$target" ] && echo "$i" && return
        done
    }

    _apply_style() {
        local n="$1"
        if [ -z "$n" ] || [ "$n" -lt 1 ] 2>/dev/null || [ "$n" -gt "$_max_style" ] 2>/dev/null; then
            echo "unknown style. run 'luka prompt list'"
            return 1
        fi
        echo "$n" > "$PROMPT_FILE"
        echo "prompt → ${PROMPT_NAMES[$n]}"
        echo "  ${PROMPT_PREVIEWS[$n]}"
        echo ""
        echo "run 'reload' to apply."
    }

    case "$action" in
        list|ls)
            local current=1
            [ -f "$PROMPT_FILE" ] && current=$(cat "$PROMPT_FILE")

            echo "Prompt styles:"
            echo ""
            for i in $(seq 1 $_max_style); do
                local name="${PROMPT_NAMES[$i]}"
                local desc="${PROMPT_PREVIEWS[$i]}"
                if [ "$i" = "$current" ]; then
                    printf "  \033[1m%d. %-10s %s  ← current\033[0m\n" "$i" "$name" "$desc"
                else
                    printf "  %d. %-10s %s\n" "$i" "$name" "$desc"
                fi
            done
            echo ""
            echo "Usage: luka prompt <1-$_max_style|name>" ;;

        set)
            local n; n=$(_resolve_style "${1:-}")
            _apply_style "$n" ;;

        show|current)
            local current=1
            [ -f "$PROMPT_FILE" ] && current=$(cat "$PROMPT_FILE")
            echo "${PROMPT_NAMES[$current]}  ${PROMPT_PREVIEWS[$current]}" ;;

        help|--help|-h)
            echo "luka prompt - prompt style management"
            echo ""
            echo "  list               show all styles"
            echo "  set <n|name>       set prompt style"
            echo "  <n|name>           shortcut for set"
            echo "  show               current style"
            echo ""
            echo "Styles:"
            for i in $(seq 1 $_max_style); do
                printf "  %d. %-10s %s\n" "$i" "${PROMPT_NAMES[$i]}" "${PROMPT_PREVIEWS[$i]}"
            done ;;

        *)
            local n; n=$(_resolve_style "$action")
            _apply_style "$n" ;;
    esac
    unset -f _resolve_style _apply_style 2>/dev/null
}