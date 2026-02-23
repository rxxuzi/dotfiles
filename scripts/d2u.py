#!/usr/bin/env python3
"""d2u - convert line endings and fix encoding issues.

Usage:
  d2u file.txt                  Convert CRLF → LF
  d2u -r src/                   Recursive
  d2u --check .                 Check only (no modification)
  d2u --crlf file.txt           Convert LF → CRLF (reverse)
  d2u --bom file.txt            Remove BOM
  d2u --dry file.txt            Dry run (show what would change)

Author  : github.com/rxxuzi
License : CC0
"""

import argparse
import os
import sys
from pathlib import Path

# Skip binary / non-text extensions
BINARY_EXT = {
    ".png", ".jpg", ".jpeg", ".gif", ".bmp", ".ico", ".webp", ".svg",
    ".mp3", ".mp4", ".avi", ".mkv", ".wav", ".flac",
    ".zip", ".tar", ".gz", ".bz2", ".xz", ".7z", ".rar",
    ".pdf", ".doc", ".docx", ".xls", ".xlsx",
    ".exe", ".dll", ".so", ".o", ".a", ".dylib",
    ".pyc", ".class", ".wasm",
    ".ttf", ".otf", ".woff", ".woff2",
    ".db", ".sqlite",
}

# Default ignore patterns (like .gitignore)
IGNORE_DIRS = {
    ".git", "node_modules", "__pycache__", ".venv", "venv",
    ".idea", ".vscode", "dist", "build", ".tox",
}

# Colors
C_RED = "\033[31m"
C_GREEN = "\033[32m"
C_YELLOW = "\033[33m"
C_CYAN = "\033[36m"
C_DIM = "\033[2m"
C_RESET = "\033[0m"


def is_binary(path: Path) -> bool:
    """Check if file is likely binary."""
    if path.suffix.lower() in BINARY_EXT:
        return True
    try:
        with open(path, "rb") as f:
            chunk = f.read(8192)
            if b"\x00" in chunk:
                return True
    except (OSError, PermissionError):
        return True
    return False


def analyze(path: Path) -> dict:
    """Analyze a file's line endings and BOM."""
    try:
        raw = path.read_bytes()
    except (OSError, PermissionError) as e:
        return {"error": str(e)}

    has_bom = raw.startswith(b"\xef\xbb\xbf")
    crlf_count = raw.count(b"\r\n")
    # LF count excluding CRLF
    lf_count = raw.count(b"\n") - crlf_count
    cr_count = raw.count(b"\r") - crlf_count

    if crlf_count > 0 and lf_count == 0:
        ending = "CRLF"
    elif lf_count > 0 and crlf_count == 0:
        ending = "LF"
    elif crlf_count > 0 and lf_count > 0:
        ending = "MIXED"
    elif cr_count > 0:
        ending = "CR"
    else:
        ending = "NONE"

    return {
        "has_bom": has_bom,
        "ending": ending,
        "crlf": crlf_count,
        "lf": lf_count,
        "cr": cr_count,
        "size": len(raw),
    }


def convert_file(path: Path, to_crlf=False, remove_bom=False, dry=False) -> str | None:
    """Convert line endings. Returns description of change, or None if skipped."""
    try:
        raw = path.read_bytes()
    except (OSError, PermissionError) as e:
        return f"error: {e}"

    original = raw
    changes = []

    # BOM removal
    if remove_bom and raw.startswith(b"\xef\xbb\xbf"):
        raw = raw[3:]
        changes.append("BOM removed")

    # Line ending conversion
    if to_crlf:
        # LF → CRLF (but don't double-convert existing CRLF)
        raw = raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n").replace(b"\n", b"\r\n")
        if raw != original:
            changes.append("LF → CRLF")
    else:
        # CRLF → LF
        new = raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
        if new != raw:
            raw = new
            changes.append("CRLF → LF")

    if not changes:
        return None

    if not dry:
        path.write_bytes(raw)

    return ", ".join(changes)


def collect_files(target: Path, recursive: bool) -> list[Path]:
    """Collect target files, respecting ignore patterns."""
    if target.is_file():
        return [target]

    files = []
    if recursive:
        for root, dirs, filenames in os.walk(target):
            # Filter ignored directories
            dirs[:] = [d for d in dirs if d not in IGNORE_DIRS]
            for fname in filenames:
                p = Path(root) / fname
                if not is_binary(p):
                    files.append(p)
    else:
        for p in target.iterdir():
            if p.is_file() and not is_binary(p):
                files.append(p)

    return sorted(files)


def main():
    parser = argparse.ArgumentParser(prog="d2u", description="Convert line endings")
    parser.add_argument("targets", nargs="+", help="files or directories")
    parser.add_argument("-r", "--recursive", action="store_true", help="recursive directory scan")
    parser.add_argument("--crlf", action="store_true", help="convert LF → CRLF (reverse mode)")
    parser.add_argument("--bom", action="store_true", help="remove UTF-8 BOM")
    parser.add_argument("--check", action="store_true", help="check only, don't modify")
    parser.add_argument("--dry", action="store_true", help="dry run (show changes)")
    parser.add_argument("-q", "--quiet", action="store_true", help="only show changed files")

    args = parser.parse_args()

    files = []
    for t in args.targets:
        p = Path(t)
        if not p.exists():
            print(f"d2u: {t}: not found", file=sys.stderr)
            continue
        files.extend(collect_files(p, args.recursive))

    if not files:
        print("d2u: no files to process", file=sys.stderr)
        sys.exit(1)

    # Check mode
    if args.check:
        found = 0
        for f in files:
            info = analyze(f)
            if "error" in info:
                continue

            problems = []
            if not args.crlf and info["ending"] in ("CRLF", "MIXED"):
                problems.append(info["ending"])
            elif args.crlf and info["ending"] in ("LF", "MIXED"):
                problems.append(info["ending"])
            if info["has_bom"]:
                problems.append("BOM")

            if problems:
                found += 1
                rel = f.relative_to(Path.cwd()) if f.is_relative_to(Path.cwd()) else f
                print(f"  {C_YELLOW}{', '.join(problems):>10}{C_RESET}  {rel}")

        if found == 0:
            print(f"  {C_GREEN}all clean{C_RESET}")
        else:
            print(f"\n  {found} file(s) need conversion")
            sys.exit(1)
        return

    # Convert mode
    converted = 0
    skipped = 0
    for f in files:
        if is_binary(f):
            continue

        result = convert_file(f, to_crlf=args.crlf, remove_bom=args.bom, dry=args.dry)
        rel = f.relative_to(Path.cwd()) if f.is_relative_to(Path.cwd()) else f

        if result is None:
            skipped += 1
            if not args.quiet:
                print(f"  {C_DIM}skip{C_RESET}  {rel}")
        else:
            converted += 1
            prefix = f"{C_CYAN}dry {C_RESET}" if args.dry else ""
            print(f"  {prefix}{C_GREEN}{result}{C_RESET}  {rel}")

    label = "would convert" if args.dry else "converted"
    print(f"\n  {label}: {converted}, skipped: {skipped}")


if __name__ == "__main__":
    main()