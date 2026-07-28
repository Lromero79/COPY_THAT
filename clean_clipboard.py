#!/usr/bin/env python3
"""
clean_clipboard.py

Transfers the current PRIMARY selection (highlighted text) into the
CLIPBOARD selection as pure UTF-8 text so that Ctrl+V in Chrome
pastes exactly the same content that was selected in a Linux terminal
or other application.

Optional ANSI escape sequence stripping is available.

Requirements (install one set depending on your session):
  X11:     xclip or xsel
  Wayland: wl-clipboard

Usage:
  python3 clean_clipboard.py
  python3 clean_clipboard.py --strip
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys

# Comprehensive ANSI escape sequence pattern
ANSI_ESCAPE_RE = re.compile(
    r"""
    \x1B  # ESC
    (?:   # 7-bit C1 Fe (except CSI)
        [@-Z\\-_]
    |     # or [
        \[
        [0-?]*  # Parameter bytes
        [ -/]*  # Intermediate bytes
        [@-~]   # Final byte
    )
    """,
    re.VERBOSE,
)


def strip_ansi(text: str) -> str:
    """Remove ANSI escape sequences from text."""
    return ANSI_ESCAPE_RE.sub("", text)


def run_command(cmd: list[str], input_data: str | None = None) -> str:
    """Run a command and return stdout as string."""
    result = subprocess.run(
        cmd,
        input=input_data,
        capture_output=True,
        text=True,
        check=False,
    )
    if result.returncode != 0 and result.stderr:
        pass
    return result.stdout


def is_wayland() -> bool:
    return os.environ.get("XDG_SESSION_TYPE", "").lower() == "wayland"


def get_primary_text() -> str:
    """Retrieve text from the PRIMARY selection."""
    if is_wayland() and shutil.which("wl-paste"):
        return run_command(["wl-paste", "--primary", "--no-newline"])
    if shutil.which("xclip"):
        return run_command(["xclip", "-o", "-selection", "primary"])
    if shutil.which("xsel"):
        return run_command(["xsel", "--primary", "--output"])
    raise RuntimeError(
        "No supported clipboard tool found.\n"
        "Install xclip, xsel (X11) or wl-clipboard (Wayland)."
    )


def set_clipboard_text(text: str) -> None:
    """Place pure text into the CLIPBOARD selection."""
    if is_wayland() and shutil.which("wl-copy"):
        subprocess.run(
            ["wl-copy", "--type", "text/plain"],
            input=text,
            text=True,
            check=True,
        )
        return
    if shutil.which("xclip"):
        subprocess.run(
            ["xclip", "-i", "-selection", "clipboard"],
            input=text,
            text=True,
            check=True,
        )
        return
    if shutil.which("xsel"):
        subprocess.run(
            ["xsel", "--clipboard", "--input"],
            input=text,
            text=True,
            check=True,
        )
        return
    raise RuntimeError(
        "No supported clipboard tool found.\n"
        "Install xclip, xsel (X11) or wl-clipboard (Wayland)."
    )


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Copy PRIMARY selection to CLIPBOARD as clean text "
        "for exact pasting into Chrome and other applications."
    )
    parser.add_argument(
        "--strip",
        action="store_true",
        help="Also strip ANSI escape sequences (colors, styles, etc.)",
    )
    args = parser.parse_args()

    try:
        text = get_primary_text()
        if args.strip:
            text = strip_ansi(text)
        text = text.replace("\r\n", "\n").replace("\r", "\n")
        set_clipboard_text(text)
        print("Clean text successfully placed on the system clipboard.")
        return 0
    except Exception as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
