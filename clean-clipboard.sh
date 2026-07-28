#!/usr/bin/env bash
#
# clean-clipboard.sh
# Copies the current PRIMARY selection (text you highlighted) into the
# CLIPBOARD selection as pure, clean text so that Ctrl+V in Chrome
# (and most other applications) pastes exactly the same content.
#
# Optional: strips ANSI escape sequences that sometimes leak from terminals.
#
# Usage:
#   ./clean-clipboard.sh          # basic clean copy (PRIMARY → CLIPBOARD)
#   ./clean-clipboard.sh --strip  # also remove ANSI color / control codes
#

set -euo pipefail

STRIP_ANSI=false

if [[ "${1:-}" == "--strip" ]]; then
    STRIP_ANSI=true
fi

# Detect environment
if command -v wl-copy >/dev/null 2>&1 && [[ "${XDG_SESSION_TYPE:-}" == "wayland" ]]; then
    # Wayland
    if $STRIP_ANSI; then
        wl-paste --primary --no-newline 2>/dev/null \
            | sed -E 's/\x1B\[[0-9;]*[a-zA-Z]//g' \
            | wl-copy --type text/plain
    else
        wl-paste --primary --no-newline 2>/dev/null \
            | wl-copy --type text/plain
    fi
    echo "Clean text placed on Wayland clipboard."
elif command -v xclip >/dev/null 2>&1; then
    # X11 with xclip
    if $STRIP_ANSI; then
        xclip -o -selection primary 2>/dev/null \
            | sed -E 's/\x1B\[[0-9;]*[a-zA-Z]//g' \
            | xclip -i -selection clipboard
    else
        xclip -o -selection primary 2>/dev/null \
            | xclip -i -selection clipboard
    fi
    echo "Clean text placed on X11 clipboard."
elif command -v xsel >/dev/null 2>&1; then
    # X11 with xsel
    if $STRIP_ANSI; then
        xsel --primary --output 2>/dev/null \
            | sed -E 's/\x1B\[[0-9;]*[a-zA-Z]//g' \
            | xsel --clipboard --input
    else
        xsel --primary --output 2>/dev/null \
            | xsel --clipboard --input
    fi
    echo "Clean text placed on X11 clipboard (xsel)."
else
    echo "Error: Neither wl-clipboard, xclip, nor xsel found." >&2
    echo "Install one of them:" >&2
    echo "  Debian/Ubuntu:  sudo apt install xclip   (or wl-clipboard)" >&2
    echo "  Fedora:         sudo dnf install xclip   (or wl-clipboard)" >&2
    echo "  Arch:           sudo pacman -S xclip     (or wl-clipboard)" >&2
    exit 1
fi
