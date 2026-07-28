# COPY_THAT

A small utility that makes text copied (selected) on Linux paste **exactly** the same way into Google Chrome (and most other applications).

## The Problem

Linux has two separate clipboards:

| Selection   | How it is filled                  | How it is pasted          |
|-------------|-----------------------------------|---------------------------|
| PRIMARY     | Simply highlighting / selecting text | Middle mouse button      |
| CLIPBOARD   | Ctrl+C / explicit copy            | Ctrl+V                    |

Chrome (and many GUI applications) primarily use the **CLIPBOARD** selection with Ctrl+V.  
When you select text in a terminal, it usually goes only into **PRIMARY**.  
This often results in mismatched or incomplete pastes.

In addition, terminal output can occasionally contain ANSI escape sequences that interfere with clean pasting.

## The Solution

This tool reads the current **PRIMARY** selection, optionally cleans it, and places pure text into the **CLIPBOARD** selection.  
After running it, Ctrl+V in Chrome pastes exactly what you selected.

## Requirements

Install one of the following depending on your session type:

**X11**
```bash
# Debian / Ubuntu / Linux Mint
sudo apt install xclip

# Fedora
sudo dnf install xclip

# Arch
sudo pacman -S xclip
```

**Wayland**
```bash
# Debian / Ubuntu
sudo apt install wl-clipboard

# Fedora
sudo dnf install wl-clipboard

# Arch
sudo pacman -S wl-clipboard
```

## Usage

### Bash version
```bash
chmod +x clean-clipboard.sh

# Basic (recommended)
./clean-clipboard.sh

# Also remove ANSI color / control codes
./clean-clipboard.sh --strip
```

### Python version (recommended on Linux)
```bash
chmod +x clean_clipboard.py

python3 clean_clipboard.py
python3 clean_clipboard.py --strip
```

### Windows PowerShell version
```powershell
# Basic
.\clean_clipboard.ps1

# Also remove ANSI color / control codes
.\clean_clipboard.ps1 -StripAnsi
```

If you receive an execution policy error, run once:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## Recommended Workflow

1. Select (highlight) the text you want in your terminal or any application.
2. Run the script (or a keyboard shortcut that calls it).
3. Switch to Chrome and press **Ctrl+V**.

The pasted content will now match the selected text exactly.

## Binding to a Keyboard Shortcut

Replace `/full/path/to/` with the actual absolute path to the script on your system  
(example: `/home/username/COPY_THAT/clean_clipboard.py`).

### GNOME (Ubuntu, Fedora Workstation, Pop!_OS, etc.)

1. Open **Settings → Keyboard → View and Customize Shortcuts**.
2. Scroll to the bottom and click **Custom Shortcuts**.
3. Click the **+** button.
4. Fill in the fields:
   - **Name**: `Clean Clipboard for Chrome`
   - **Command**: `/full/path/to/clean_clipboard.py`  
     (or `/full/path/to/clean_clipboard.py --strip` if you want ANSI stripping)
   - **Shortcut**: Press the key combination you prefer (recommended: `Super + C` or `Ctrl + Shift + C`)
5. Click **Add**.

### KDE Plasma

1. Open **System Settings → Shortcuts → Custom Shortcuts**.
2. Right-click in the left panel → **New → Global Shortcut → Command/URL**.
3. Name it `Clean Clipboard`.
4. In the **Trigger** tab, set your desired key combination.
5. In the **Action** tab, enter the full path to the script:
   ```
   /full/path/to/clean_clipboard.py
   ```
6. Click **Apply**.

### XFCE

1. Open **Settings → Keyboard → Application Shortcuts**.
2. Click **Add**.
3. Enter the command: `/full/path/to/clean_clipboard.py`
4. Press the desired key combination when prompted.

### i3

Add this line to your `~/.config/i3/config` file:

```
bindsym $mod+c exec --no-startup-id /full/path/to/clean_clipboard.py
```

Then reload i3 with `$mod+Shift+r`.

### Sway

Add this line to your `~/.config/sway/config` file:

```
bindsym $mod+c exec /full/path/to/clean_clipboard.py
```

Reload with `$mod+Shift+c`.

### Hyprland

Add this line to your `~/.config/hypr/hyprland.conf` file:

```
bind = SUPER, C, exec, /full/path/to/clean_clipboard.py
```

Then reload the configuration.

## Next Steps for Verification

Follow these steps to confirm the tool works correctly:

1. **Install a clipboard utility** (if not already present):
   - X11: `sudo apt install xclip` (or equivalent for your distribution)
   - Wayland: `sudo apt install wl-clipboard`

2. **Make the script executable** (if needed):
   ```bash
   chmod +x /path/to/COPY_THAT/clean_clipboard.py
   ```

3. **Select test text** in a terminal (for example, highlight a multi-line command or a block of code).

4. **Run the tool**:
   ```bash
   python3 /path/to/COPY_THAT/clean_clipboard.py
   ```
   You should see the message: `Clean text successfully placed on the system clipboard.`

5. **Paste into Chrome**:
   - Open a new tab or a text field in Chrome.
   - Press **Ctrl + V**.
   - Verify that the pasted content matches exactly what you selected (including line breaks and special characters).

6. **Optional – test ANSI stripping**:
   ```bash
   python3 /path/to/COPY_THAT/clean_clipboard.py --strip
   ```
   Select colored terminal output and confirm that control codes are removed while the visible text remains intact.

7. **Bind a keyboard shortcut** (see previous section) and repeat steps 3–5 using the shortcut instead of running the command manually.

If the paste still does not match, confirm that the correct clipboard tool is installed for your session type (X11 vs Wayland) and that the absolute path to the script is correct.

## Files

| File                  | Description                                      |
|-----------------------|--------------------------------------------------|
| `clean_clipboard.py`  | Main Python implementation (recommended on Linux)|
| `clean-clipboard.sh`  | Lightweight Bash alternative                     |
| `clean_clipboard.ps1` | Windows PowerShell version                       |
| `README.md`           | This documentation                               |
| `LICENSE`             | Apache License 2.0                               |
| `NOTICE`              | Copyright and attribution notice                 |
| `.gitignore`          | Git ignore rules                                 |

## License

Licensed under the Apache License, Version 2.0.  
You may obtain a copy of the License at:

http://www.apache.org/licenses/LICENSE-2.0
