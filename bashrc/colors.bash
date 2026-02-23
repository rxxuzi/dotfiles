# =============================================================================
#  luka colors.bash
#  Loads prompt colors from shared palette JSON (@ field).
#  Loaded BEFORE prompt.bash.
#  Author  : github.com/rxxuzi
# =============================================================================

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

fg() {
    if [ $# -eq 1 ]; then
        printf '\[\e[38;5;%sm\]' "$1"
    elif [ $# -eq 3 ]; then
        printf '\[\e[38;2;%s;%s;%sm\]' "$1" "$2" "$3"
    fi
}

reset='\[\e[0m\]'
bold='\[\e[1m\]'

_luka_load_prompt_colors() {
    local palette_dir="$DOTFILES_DIR/palette"
    local current_file="$DOTFILES_DIR/.current_theme"
    local theme_name="origin"

    [ -f "$current_file" ] && theme_name=$(cat "$current_file")

    local json_file="$palette_dir/${theme_name}.json"

    if [ -f "$json_file" ] && command -v python3 &>/dev/null; then
        eval "$(python3 -c "
import json
with open('$json_file') as f:
    d = json.load(f)
colors = d.get('@', ['#64FF64','#6464FF','#FFFFFF','#3232FF'])
for i, c in enumerate(colors[:4]):
    r, g, b = int(c[1:3],16), int(c[3:5],16), int(c[5:7],16)
    print(f'LUKA_C{i+1}=\"{r} {g} {b}\"')
" 2>/dev/null)"
    else
        LUKA_C1="100 255 100"
        LUKA_C2="100 100 255"
        LUKA_C3="255 255 255"
        LUKA_C4="50 50 255"
    fi
}

_luka_load_prompt_colors

c1=$(fg $LUKA_C1)
c2=$(fg $LUKA_C2)
c3=$(fg $LUKA_C3)
c4=$(fg $LUKA_C4)

unset -f _luka_load_prompt_colors
