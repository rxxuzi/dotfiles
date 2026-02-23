# =============================================================================
#  luka prompt.bash
#  Dynamic prompt with 7 styles. Built via PROMPT_COMMAND.
#
#  Styles:
#    1  twoline   two-line Kali style
#    2  oneline   simple one-line
#    3  arrow     Pure/Starship, exit-code colors
#    4  minimal   path only, no git
#    5  classic   user@host:path
#    6  tokyo     Starship/Spaceship, lang detect, duration
#    7  maximum   exit code + user + git + duration
#
#  Requires: colors.bash (c1-c4, bold, reset), git.bash (__luka_git_ps1)
#  Author  : github.com/rxxuzi
# =============================================================================

export VIRTUAL_ENV_DISABLE_PROMPT=1

# ---- Save palette colors before cleanup ----
_pc1="$c1" _pc2="$c2" _pc3="$c3" _pc4="$c4"
_pbold="$bold" _preset="$reset"

unset -f fg 2>/dev/null
unset bold reset c1 c2 c3 c4

# ---- Load style ----
_luka_prompt_style=1
[ -f "$DOTFILES_DIR/.current_prompt" ] && \
    _luka_prompt_style=$(cat "$DOTFILES_DIR/.current_prompt")

# ---- Timer (DEBUG trap captures command start time) ----
trap '_luka_timer=${_luka_timer:-$SECONDS}' DEBUG

# ---- Language detection (for tokyo style) ----
__luka_lang_ps1() {
    if [ -f "Cargo.toml" ]; then
        local v; v=$(rustc --version 2>/dev/null | awk '{print $2}')
        [ -n "$v" ] && echo "rs v$v" && return
    fi
    if [ -f "package.json" ]; then
        local v; v=$(node --version 2>/dev/null)
        [ -n "$v" ] && echo "node $v" && return
    fi
    if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || \
       [ -f "setup.py" ] || [ -f "Pipfile" ]; then
        local v; v=$(python3 --version 2>/dev/null | awk '{print $2}')
        [ -n "$v" ] && echo "py v$v" && return
    fi
    if [ -f "go.mod" ]; then
        local v; v=$(go version 2>/dev/null | awk '{print $3}' | sed 's/go//')
        [ -n "$v" ] && echo "go v$v" && return
    fi
    if [ -f "pom.xml" ] || [ -f "build.gradle" ] || [ -f "build.gradle.kts" ]; then
        local v; v=$(java --version 2>/dev/null | head -1 | awk '{print $2}')
        [ -n "$v" ] && echo "java v$v" && return
    fi
}

# ---- Build prompt (called every time before prompt displays) ----
_luka_build_prompt() {
    local ec=$?
    echo  # blank line between prompts

    # Command duration
    local dur=""
    if [ -n "${_luka_timer:-}" ]; then
        local elapsed=$((SECONDS - _luka_timer))
        unset _luka_timer
        [ "$elapsed" -ge 2 ] && dur="${elapsed}s"
    fi

    # Git info (standard format)
    local git; git=$(__luka_git_ps1 2>/dev/null)

    # Escape sequences
    local R='\[\e[0m\]'
    local DIM='\[\e[2m\]'
    local BLD='\[\e[1m\]'
    local GRN='\[\e[32m\]'
    local RED='\[\e[31m\]'
    local YLW='\[\e[33m\]'
    local MGN='\[\e[35m\]'
    local CYN='\[\e[36m\]'

    # Virtual env
    local venv=""
    [ -n "${VIRTUAL_ENV:-}" ] && venv="($(basename "$VIRTUAL_ENV")) "

    case "$_luka_prompt_style" in

        # 1: twoline  ┌──(user)-[~/path] (branch *)
        #             └─$
        1)
            PS1="${_pc1}┌──"
            [ -n "$venv" ] && PS1+="(${_pbold}${venv% }${_pc1})"
            PS1+="(${_pc2}\u${_pc1})-[${_pbold}${_pc3}\w${_pc1}]"
            [ -n "$git" ] && PS1+=" ${DIM}${git}${R}"
            PS1+="\n${_pc1}└─${_pc4}\$${_preset} "
            ;;

        # 2: oneline  user:~/path (branch *) $
        2)
            PS1="${venv}${_pc2}\u${_preset}:${_pbold}${_pc3}\w${_preset}"
            [ -n "$git" ] && PS1+=" ${DIM}${git}${R}"
            PS1+="\$ "
            ;;

        # 3: arrow  ~/path (branch *)
        #          ❯  (green = success, red = fail)
        3)
            PS1="${BLD}${_pc3}\w${R}"
            [ -n "$git" ] && PS1+=" ${DIM}${git}${R}"
            [ -n "$dur" ] && PS1+=" ${DIM}took ${YLW}${dur}${R}"
            PS1+="\n"
            if [ "$ec" -eq 0 ]; then
                PS1+="${GRN}❯${R} "
            else
                PS1+="${RED}❯${R} "
            fi
            ;;

        # 4: minimal  ~/path $
        4)
            PS1="${_pc3}\w${_preset} ${_pc4}\$${_preset} "
            ;;

        # 5: classic  user@host:~/path (branch *) $
        5)
            PS1="${_pc1}\u${_pc2}@\h${_preset}:${_pbold}${_pc3}\w${_preset}"
            [ -n "$git" ] && PS1+=" ${DIM}${git}${R}"
            PS1+="\$ "
            ;;

        # 6: tokyo  (Starship/Spaceship inspired)
        #   dotfiles on git main [+*?] via py v3.11 took 3s
        #   ❯
        6)
            # Project-relative path (or ~/path if not in git)
            local dir
            local git_root; git_root=$(git rev-parse --show-toplevel 2>/dev/null)
            if [ -n "$git_root" ]; then
                local proj; proj=$(basename "$git_root")
                local rel="${PWD#"$git_root"}"
                dir="${proj}${rel}"          # f/src/runners
            else
                dir="${PWD/#$HOME/\~}"       # ~/random/dir
            fi
            
            PS1="${BLD}${CYN}${dir}${R}"

            # Git: "on git branch [status]"
            local branch
            branch=$(git symbolic-ref --short HEAD 2>/dev/null) || \
            branch=$(git rev-parse --short HEAD 2>/dev/null)
            if [ -n "$branch" ]; then
                PS1+=" ${DIM}on${R} ${BLD}${YLW}git ${branch}${R}"
                local gs; gs=$(git status --porcelain 2>/dev/null)
                if [ -n "$gs" ]; then
                    local marks=""
                    echo "$gs" | grep -q '^[MADRC]' && marks+="+"
                    echo "$gs" | grep -q '^.[MD]'   && marks+="*"
                    echo "$gs" | grep -q '^??'       && marks+="?"
                    [ -n "$marks" ] && PS1+=" ${RED}[${marks}]${R}"
                fi
            fi

            # Language detection
            local lang; lang=$(__luka_lang_ps1 2>/dev/null)
            [ -n "$lang" ] && PS1+=" ${DIM}via${R} ${BLD}${MGN}${lang}${R}"

            # Duration
            [ -n "$dur" ] && PS1+=" ${DIM}took${R} ${BLD}${YLW}${dur}${R}"

            PS1+="\n"
            if [ "$ec" -eq 0 ]; then
                PS1+="${GRN}❯${R} "
            else
                PS1+="${RED}❯${R} "
            fi
            ;;

        # 7: maximum  (full info)
        #   ┌─[✓ 0]─[rxx]─[~/dotfiles]─(main +*?)─[3s]
        #   └─$
        #   ┌─[✗ 127]─[rxx]─[~/dotfiles]─(main +*?)
        #   └─$
        7)
            local ec_color="${GRN}" ec_sym="✓"
            [ "$ec" -ne 0 ] && ec_color="${RED}" && ec_sym="✗"

            PS1="${_pc1}┌─[${ec_color}${ec_sym} ${ec}${R}${_pc1}]"
            PS1+="─[${_pc2}\u${_pc1}]"
            PS1+="─[${_pbold}${_pc3}\w${R}${_pc1}]"
            [ -n "$git" ] && PS1+="─${DIM}${git}${R}"
            [ -n "$dur" ] && PS1+="─[${YLW}${dur}${R}]"
            PS1+="\n${_pc1}└─${_pc4}\$${_preset} "
            ;;

        *)
            PS1="\u@\h:\w\$ "
            ;;
    esac

    # Terminal title
    case "$TERM" in
        xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty)
            PS1="\[\e]0;\u@\h: \w\a\]$PS1" ;;
    esac
}

PROMPT_COMMAND='_luka_build_prompt'