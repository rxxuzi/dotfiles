#!/usr/bin/env python3
# -----------------------------------------------------------------------------
#  generate.py - Vim colorscheme generator
#  Reads base.vim template + JSON palette → outputs .vim colorscheme
#  Author  : github.com/rxxuzi
#  License : CC0
# -----------------------------------------------------------------------------

import json
import sys
import os
import re
from pathlib import Path


def hex_to_xterm256(hex_color: str) -> str:
    """Convert #RRGGBB to nearest xterm-256 color index."""
    if hex_color == "NONE" or not hex_color.startswith("#"):
        return hex_color

    r = int(hex_color[1:3], 16)
    g = int(hex_color[3:5], 16)
    b = int(hex_color[5:7], 16)

    # Check grayscale ramp (232-255)
    if r == g == b:
        if r < 8:
            return "16"
        if r > 248:
            return "231"
        return str(round((r - 8) / 247 * 24) + 232)

    # Map to 6x6x6 color cube (16-231)
    ri = round(r / 255 * 5)
    gi = round(g / 255 * 5)
    bi = round(b / 255 * 5)
    return str(16 + 36 * ri + 6 * gi + bi)


def generate(base_path: str, json_path: str, output_path: str) -> None:
    """Generate a .vim colorscheme from base template + JSON palette."""
    with open(json_path, "r") as f:
        data = json.load(f)

    with open(base_path, "r") as f:
        template = f.read()

    name = data.get("name", Path(json_path).stem)

    # Build replacement map
    replacements = {}

    for key in ["x", "z", "c", "@"]:
        val = data.get(key)
        if val is None:
            continue

        if isinstance(val, str):
            val = [val]

        for i, color in enumerate(val):
            gui_key = f"gui_{key}_{i}"
            ct_key = f"ct_{key}_{i}"
            replacements[gui_key] = color if color != "NONE" else "NONE"
            replacements[ct_key] = hex_to_xterm256(color) if color != "NONE" else "NONE"

    # Handle 'a' field (can be string or array)
    a_val = data.get("a")
    if a_val is not None:
        if isinstance(a_val, str):
            a_val = [a_val]
        a_indices = sorted(set(int(m) for m in re.findall(r'\{gui_a_(\d+)\}', template)))
        for idx in a_indices:
            color = a_val[idx] if idx < len(a_val) else a_val[-1]
            replacements[f"gui_a_{idx}"] = color
            replacements[f"ct_a_{idx}"] = hex_to_xterm256(color)

    # Replace all placeholders
    result = template
    for placeholder, value in replacements.items():
        result = result.replace("{" + placeholder + "}", str(value))

    # Update colorscheme name
    result = result.replace('let g:colors_name="akari"', f'let g:colors_name="{name}"')

    # Check for unreplaced placeholders
    unreplaced = re.findall(r"\{(?:gui|ct)_[a-z@]_\d+\}", result)
    if unreplaced:
        print(f"[WARN]  Unreplaced placeholders in {name}: {set(unreplaced)}", file=sys.stderr)

    # Write output
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, "w") as f:
        f.write(result)

    print(f"[GEN]   {name}.vim -> {output_path}")


def main():
    if len(sys.argv) < 2:
        print("Usage: generate.py [palette_name ...] [--all]")
        print("")
        print("Options:")
        print("  --all                Generate all palettes")
        print("  --base <path>        Path to base.vim (default: ./base.vim)")
        print("  --out  <dir>         Output directory (default: ./colors/)")
        print("  --palette <dir>      Palette directory (default: ../palette/)")
        sys.exit(1)

    script_dir = Path(__file__).parent
    vim_dir = script_dir.parent if script_dir.name == "scripts" else script_dir

    # Parse arguments
    base_path = str(vim_dir / "base.vim")
    output_dir = str(vim_dir / "colors")
    palette_dir = vim_dir.parent / "palette"  # Default: dotfiles/palette/
    targets = []
    gen_all = False

    i = 1
    while i < len(sys.argv):
        arg = sys.argv[i]
        if arg == "--base" and i + 1 < len(sys.argv):
            base_path = sys.argv[i + 1]
            i += 2
        elif arg == "--out" and i + 1 < len(sys.argv):
            output_dir = sys.argv[i + 1]
            i += 2
        elif arg == "--palette" and i + 1 < len(sys.argv):
            palette_dir = Path(sys.argv[i + 1])
            i += 2
        elif arg == "--all":
            gen_all = True
            i += 1
        else:
            targets.append(arg)
            i += 1

    if gen_all:
        targets = sorted(palette_dir.glob("*.json"))
    else:
        targets = [Path(t) if os.path.exists(t) else palette_dir / f"{t}.json" for t in targets]

    if not targets:
        print("[ERROR] No palette files found.")
        sys.exit(1)

    for json_path in targets:
        json_path = Path(json_path)
        if not json_path.exists():
            print(f"[ERROR] Not found: {json_path}")
            continue

        name = json_path.stem
        output_path = os.path.join(output_dir, f"{name}.vim")
        generate(base_path, str(json_path), output_path)

    print(f"[DONE]  Output: {output_dir}/")


if __name__ == "__main__":
    main()
