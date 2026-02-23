# =============================================================================
#  luka git.bash
#  Provides __luka_git_ps1 for prompt integration.
#  Loaded BEFORE prompt.bash.
#  Author  : github.com/rxxuzi
# =============================================================================

__luka_lang_ps1() {
    # Walk up to find project root (stop at $HOME or /)
    local dir="$PWD"
    while [ "$dir" != "/" ] && [ "$dir" != "$HOME" ]; do
        if [ -f "$dir/Cargo.toml" ]; then
            local v; v=$(rustc --version 2>/dev/null | awk '{print $2}')
            [ -n "$v" ] && echo "rs v$v"; return
        fi
        if [ -f "$dir/package.json" ]; then
            local v; v=$(node --version 2>/dev/null)
            [ -n "$v" ] && echo "node $v"; return
        fi
        if [ -f "$dir/requirements.txt" ] || [ -f "$dir/pyproject.toml" ] || \
           [ -f "$dir/setup.py" ] || [ -f "$dir/Pipfile" ]; then
            local v; v=$(python3 --version 2>/dev/null | awk '{print $2}')
            [ -n "$v" ] && echo "py v$v"; return
        fi
        if [ -f "$dir/go.mod" ]; then
            local v; v=$(go version 2>/dev/null | awk '{print $3}' | sed 's/go//')
            [ -n "$v" ] && echo "go v$v"; return
        fi
        if [ -f "$dir/pom.xml" ] || [ -f "$dir/build.gradle" ]; then
            local v; v=$(java --version 2>/dev/null | head -1 | awk '{print $2}')
            [ -n "$v" ] && echo "java v$v"; return
        fi
        dir=$(dirname "$dir")
    done
}