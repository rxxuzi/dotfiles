#!/usr/bin/env python3
"""serve - simple HTTP file server.

Usage:
  serve                    Serve current directory on port 8000
  serve -p 3000            Specify port
  serve -d ~/projects      Specify directory
  serve -o                 Open browser automatically
  serve -b 0.0.0.0         Bind to all interfaces (LAN access)

Author  : github.com/rxxuzi
License : CC0
"""

import argparse
import http.server
import os
import socket
import sys
import webbrowser
import functools
from pathlib import Path


class ColorHandler(http.server.SimpleHTTPRequestHandler):
    """HTTP handler with colored log output."""

    COLORS = {
        2: "\033[32m",  # 2xx green
        3: "\033[33m",  # 3xx yellow
        4: "\033[31m",  # 4xx red
        5: "\033[35m",  # 5xx magenta
    }
    RESET = "\033[0m"

    def log_message(self, format, *args):
        code = args[1] if len(args) > 1 else ""
        try:
            code_int = int(code)
            color = self.COLORS.get(code_int // 100, "")
        except (ValueError, TypeError):
            color = ""

        sys.stderr.write(
            f"  {color}{self.address_string()} - {format % args}{self.RESET}\n"
        )

    def end_headers(self):
        # CORS headers for local dev
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


def get_local_ip():
    """Get LAN IP address."""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "unknown"


def find_free_port(start=8000, end=9000):
    """Find next available port."""
    for port in range(start, end):
        try:
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            s.bind(("", port))
            s.close()
            return port
        except OSError:
            continue
    return None


def main():
    parser = argparse.ArgumentParser(
        prog="serve",
        description="Simple HTTP file server",
    )
    parser.add_argument("-p", "--port", type=int, default=8000, help="port (default: 8000)")
    parser.add_argument("-d", "--dir", type=str, default=".", help="directory to serve (default: .)")
    parser.add_argument("-b", "--bind", type=str, default="127.0.0.1", help="bind address (default: 127.0.0.1)")
    parser.add_argument("-o", "--open", action="store_true", help="open browser")
    parser.add_argument("--no-color", action="store_true", help="disable colored output")

    args = parser.parse_args()

    # Resolve directory
    directory = Path(args.dir).resolve()
    if not directory.is_dir():
        print(f"error: not a directory: {directory}", file=sys.stderr)
        sys.exit(1)

    os.chdir(directory)

    # Check port availability, auto-increment if taken
    port = args.port
    try:
        test = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        test.bind((args.bind, port))
        test.close()
    except OSError:
        new_port = find_free_port(port + 1)
        if new_port is None:
            print(f"error: no available port found", file=sys.stderr)
            sys.exit(1)
        print(f"  port {port} in use, using {new_port}")
        port = new_port

    # Select handler
    handler = http.server.SimpleHTTPRequestHandler if args.no_color else ColorHandler

    server = http.server.HTTPServer((args.bind, port), handler)

    url = f"http://{args.bind}:{port}"
    local_ip = get_local_ip()

    print(f"  serving {directory}")
    print(f"  local   http://{args.bind}:{port}")
    if args.bind == "0.0.0.0":
        print(f"  network http://{local_ip}:{port}")
    print(f"  stop    Ctrl+C")
    print()

    if args.open:
        webbrowser.open(url)

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n  stopped.")
        server.server_close()


if __name__ == "__main__":
    main()