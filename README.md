# dotfiles

Personal dotfiles managed by **luka** .

One JSON palette controls both terminal prompt colors and Vim colorschemes.


## Quick Start

```bash
git clone https://github.com/rxxuzi/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
source ~/.bashrc
```

> **Non-destructive:** The installer appends one line to your existing `~/.bashrc`. It never overwrites it.

## Palette Format

A single JSON defines colors for both the terminal prompt and Vim:

```json
{
    "name" : "akari",
    "x" : ["#ffffff", "#4a374a"],
    "z" : ["#000000", "#222222"],
    "c" : ["#fe92df", "#fdfe96", "#99f398", "#7cdffe", "#a971f4", "#feac8c"],
    "a" : "#b10fa4",
    "@" : ["#99f398", "#7cdffe", "#fdfe96", "#fe92df"]
}
```

| Key | Purpose | Used by |
|-----|---------|---------|
| `@` | Prompt colors (c1, c2, c3, c4) | `colors.bash` → `prompt.bash` |
| `x` | Text / comment colors | Vim (`base.vim`) |
| `z` | Background colors | Vim (`base.vim`) |
| `c` | Syntax highlight colors | Vim (`base.vim`) |
| `a` | Accent color | Vim (`base.vim`) |

## luka Commands

### Theme

```bash
luka color list                  # List palettes with color preview
luka color set akari             # Apply to both prompt + vim
luka color set 2                 # Apply by number
luka color set 2 --prompt        # Prompt only
luka color set 2 --vim           # Vim only
luka color show                  # Show current theme details
luka color gen                   # Regenerate all .vim colorschemes
luka color new mytheme           # Create new palette template
```

### System

```bash
luka version                     # Show current version
luka version --check             # Check GitHub for updates
luka pull                        # git pull + regenerate colorschemes
luka setup                       # Re-run installer
luka help                        # Show all commands
```

## @ Function

PATH management utility loaded as a bash function:

```bash
@ list                           # List all PATH entries
@ += ~/tools/bin                 # Add temporarily (current session)
@ ++= ~/tools/bin               # Add persistently (writes to path.local)
@ -= ~/tools/bin                 # Remove from PATH
@ !                              # Deduplicate PATH
@ check                          # Find broken PATH entries
@ find python3                   # Locate command in PATH
```

Persistent additions (`++=`) write to `path.local` which is **gitignored** — `luka pull` will never cause conflicts.

## .local Files

Files ending in `.local` are gitignored and loaded automatically after their counterpart:

| File | Purpose |
|------|---------|
| `path.local` | Machine-specific PATHs (written by `@ ++=`) |
| `aliases.local` | Machine-specific aliases |
| `functions.local` | Machine-specific functions |
| `colors.local` | Color overrides |
| `prompt.local` | Prompt overrides |

This separation means `luka pull` updates shared config without touching machine-specific settings.

### Colorscheme Generation

```bash
luka color gen           # Generate all .vim from palette/*.json
luka color gen akari     # Generate specific theme

# Or manually:
cd ~/dotfiles/vim
python3 generate.py --all
python3 generate.py akari
```

Requires `base.vim` (template with placeholders) and palette JSON files.

## Install / Uninstall

### Install

```bash
git clone https://github.com/rxxuzi/dotfiles.git ~/dotfiles
./dotfiles/install.sh
source ~/.bashrc
```

### Update

```bash
luka pull
# or
luka version --check    # check first
luka pull               # then update
```

### Uninstall

Remove these lines from `~/.bashrc`:

```bash
# === Luka Dotfiles ===
source "$HOME/dotfiles/bashrc/luka.bash"
```

Then clean up symlinks:

```bash
rm -f ~/.vimrc ~/.gitconfig ~/.gitignore_global ~/.tmux.conf
rm -rf ~/dotfiles
```

## Dependencies

| Required | Optional |
|----------|----------|
| bash 4+ | python3 (colorscheme generation) |
| git | curl (version check, wttr, cheat) |
| vim | tmux |

## License

CC0
