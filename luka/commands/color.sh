#!/usr/bin/env bash
# -----------------------------------------------------------------------------
#  luka color - Unified theme management (prompt + vim)
#  One JSON palette controls both prompt and Vim colorscheme.
#  Author  : github.com/rxxuzi
#  License : CC0
# -----------------------------------------------------------------------------

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
PALETTE_DIR="$DOTFILES_DIR/palette"
CURRENT_FILE="$DOTFILES_DIR/.current_theme"

_preview_at() {
    local json="$1"
    command -v python3 &>/dev/null && [ -f "$json" ] && python3 -c "
import json, sys
with open('$json') as f: d = json.load(f)
for c in d.get('@', [])[:4]:
    r, g, b = int(c[1:3],16), int(c[3:5],16), int(c[5:7],16)
    sys.stdout.write(f'\033[38;2;{r};{g};{b}m██\033[0m')
" 2>/dev/null
}

_preview_c() {
    local json="$1"
    command -v python3 &>/dev/null && [ -f "$json" ] && python3 -c "
import json, sys
with open('$json') as f: d = json.load(f)
for c in d.get('c', [])[:6]:
    r, g, b = int(c[1:3],16), int(c[3:5],16), int(c[5:7],16)
    sys.stdout.write(f'\033[38;2;{r};{g};{b}m██\033[0m')
" 2>/dev/null
}

_gen_vim() {
    local name="$1"
    local json="$PALETTE_DIR/${name}.json"
    local base="$DOTFILES_DIR/vim/base.vim"
    local out_dir="$DOTFILES_DIR/vim/colors"

    [ ! -f "$json" ] && echo "[ERROR] Palette not found: $name" && return 1
    [ ! -f "$base" ] && echo "[ERROR] base.vim not found" && return 1

    mkdir -p "$out_dir"
    python3 "$DOTFILES_DIR/vim/generate.py" "$name" --base "$base" --out "$out_dir" 2>/dev/null
    [ $? -eq 0 ] && echo "[GEN]   ${name}.vim" || echo "[ERROR] Failed: ${name}.vim"
}

luka_color() {
    local action="${1:-list}"
    shift 2>/dev/null

    case "$action" in
        # === list ===
        list|ls)
            local current=""
            [ -f "$CURRENT_FILE" ] && current=$(cat "$CURRENT_FILE")

            echo "Available palettes:"
            echo ""
            echo "     Name          @(prompt)     c(vim)"
            echo "     ───────────── ──────────── ────────────"

            local i=1
            for json in "$PALETTE_DIR"/*.json; do
                [ ! -f "$json" ] && continue
                local name; name=$(basename "$json" .json)
                local p_at; p_at=$(_preview_at "$json")
                local p_c;  p_c=$(_preview_c "$json")

                if [ "$name" = "$current" ]; then
                    printf "  \033[1m%d. %-13s %s  %s  ← current\033[0m\n" "$i" "$name" "$p_at" "$p_c"
                else
                    printf "  %d. %-13s %s  %s\n" "$i" "$name" "$p_at" "$p_c"
                fi
                ((i++))
            done
            echo ""
            echo "Usage: luka color set <n|name> [--prompt|--vim]" ;;

        # === set ===
        set|apply)
            local target="${1:-}"
            local scope="${2:---all}"

            [ -z "$target" ] && echo "[ERROR] Usage: luka color set <n|name> [--prompt|--vim]" && return 1

            local theme_name="" json_file=""
            if [[ "$target" =~ ^[0-9]+$ ]]; then
                local files=("$PALETTE_DIR"/*.json)
                local idx=$((target - 1))
                if [ "$idx" -ge 0 ] && [ "$idx" -lt "${#files[@]}" ]; then
                    json_file="${files[$idx]}"
                    theme_name=$(basename "$json_file" .json)
                else
                    echo "[ERROR] Invalid: $target (1-${#files[@]})"; return 1
                fi
            else
                json_file="$PALETTE_DIR/$target.json"
                theme_name="$target"
            fi
            [ ! -f "$json_file" ] && echo "[ERROR] Not found: $target" && return 1

            local do_prompt=0 do_vim=0
            case "$scope" in
                --prompt|-p) do_prompt=1 ;;
                --vim|-v)    do_vim=1 ;;
                *)           do_prompt=1; do_vim=1 ;;
            esac

            if [ $do_prompt -eq 1 ]; then
                echo "$theme_name" > "$CURRENT_FILE"
                printf "[OK]    Prompt → %s  " "$theme_name"; _preview_at "$json_file"; echo ""
            fi
            if [ $do_vim -eq 1 ]; then
                [ ! -f "$DOTFILES_DIR/vim/colors/${theme_name}.vim" ] && _gen_vim "$theme_name"
                echo "$theme_name" > "$DOTFILES_DIR/vim/.current_colorscheme"
                local vimrc="$DOTFILES_DIR/vim/.vimrc"
                if [ -f "$vimrc" ]; then
                    if grep -q "^colorscheme " "$vimrc"; then
                        sed -i "s/^colorscheme .*/colorscheme $theme_name/" "$vimrc"
                    else
                        echo -e "\n\" Set by luka\ncolorscheme $theme_name" >> "$vimrc"
                    fi
                fi
                printf "[OK]    Vim    → %s  " "$theme_name"; _preview_c "$json_file"; echo ""
            fi
            echo ""
            [ $do_prompt -eq 1 ] && echo "        Run 'reload' to apply prompt."
            [ $do_vim -eq 1 ]    && echo "        Restart Vim or :colorscheme $theme_name" ;;

        # === show ===
        show|current)
            local current="(none)" vim_current="(none)"
            [ -f "$CURRENT_FILE" ] && current=$(cat "$CURRENT_FILE")
            [ -f "$DOTFILES_DIR/vim/.current_colorscheme" ] && vim_current=$(cat "$DOTFILES_DIR/vim/.current_colorscheme")

            echo "Current theme:"
            echo "  Prompt : $current"
            echo "  Vim    : $vim_current"

            local json="$PALETTE_DIR/${current}.json"
            [ -f "$json" ] && command -v python3 &>/dev/null && python3 -c "
import json, sys
with open('$json') as f: d = json.load(f)
print()
for label, key in [('@ prompt ', '@'), ('x text   ', 'x'), ('z bg     ', 'z'), ('c syntax ', 'c'), ('a accent ', 'a')]:
    val = d.get(key)
    if val is None: continue
    if isinstance(val, str): val = [val]
    sys.stdout.write(f'  {label}: ')
    for c in val:
        if not c.startswith('#'):
            sys.stdout.write(f'[{c}] '); continue
        r, g, b = int(c[1:3],16), int(c[3:5],16), int(c[5:7],16)
        sys.stdout.write(f'\033[38;2;{r};{g};{b}m██\033[0m ')
    print()
print()
" 2>/dev/null ;;

        # === gen ===
        gen|generate)
            local target="${1:-}"
            command -v python3 &>/dev/null || { echo "[ERROR] python3 required"; return 1; }
            if [ -n "$target" ]; then
                _gen_vim "$target"
            else
                for json in "$PALETTE_DIR"/*.json; do
                    [ ! -f "$json" ] && continue
                    _gen_vim "$(basename "$json" .json)"
                done
            fi
            mkdir -p "$HOME/.vim/colors"
            for f in "$DOTFILES_DIR/vim/colors"/*.vim; do
                [ ! -f "$f" ] && continue
                ln -sf "$f" "$HOME/.vim/colors/$(basename "$f")"
            done
            echo "[DONE]  Linked to ~/.vim/colors/" ;;

        # === new ===
        new|create)
            local name="$1"
            [ -z "$name" ] && echo "Usage: luka color new <name>" && return 1
            local f="$PALETTE_DIR/${name}.json"
            [ -f "$f" ] && echo "[ERROR] Already exists: $name" && return 1
            cat > "$f" << TEMPLATE
{
    "name" : "$name",
    "x" : ["#FEFEFE", "#555555"],
    "z" : ["#111111", "#222222"],
    "c" : ["#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4", "#FFEAA7", "#DDA0DD", "#98D8C8", "#F7DC6F", "#BB8FCE"],
    "a" : "#FFFFFF",
    "@" : ["#FF6B6B", "#4ECDC4", "#45B7D1", "#FFEAA7"]
}
TEMPLATE
            echo "[NEW]   $f"
            echo "        Edit colors, then: luka color set $name" ;;

        # === help ===
        help|--help|-h)
            echo "luka color - Unified theme management"
            echo ""
            echo "One JSON palette controls both prompt and Vim."
            echo "  @  → prompt colors (c1-c4)    c  → vim syntax"
            echo "  x  → vim text/comment          z  → vim background"
            echo "  a  → vim accent"
            echo ""
            echo "Commands:"
            echo "  list                         List palettes"
            echo "  set <n|name>                 Apply to both"
            echo "  set <n|name> --prompt        Prompt only"
            echo "  set <n|name> --vim           Vim only"
            echo "  show                         Current theme"
            echo "  gen [name]                   Generate .vim files"
            echo "  new <name>                   Create palette" ;;

        *) echo "[ERROR] Unknown: $action"; return 1 ;;
    esac
}
