# clean_clipboard.ps1
#
# COPY_THAT - Windows PowerShell version
# Cleans the current clipboard content so it pastes cleanly into browsers
# and other applications. Useful when text comes from terminals, WSL,
# or sources that may contain ANSI escape sequences or inconsistent
# line endings.
#
# Usage:
#   .\clean_clipboard.ps1
#   .\clean_clipboard.ps1 -StripAnsi
#
# Requirements:
#   Windows PowerShell 5.1+ or PowerShell 7+
#   No extra modules needed (uses built-in Get-Clipboard / Set-Clipboard)

param(
    [switch]$StripAnsi
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Remove-AnsiSequences {
    param([string]$Text)

    # Comprehensive ANSI escape sequence pattern
    $ansiPattern = '\x1B(?:[@-Z\\-_|\[[0-?]*[ -/]*[@-~])'
    return [regex]::Replace($Text, $ansiPattern, '')
}

try {
    # Read current clipboard text
    $text = Get-Clipboard -Raw -ErrorAction Stop

    if ([string]::IsNullOrEmpty($text)) {
        Write-Host "Clipboard is empty. Nothing to clean."
        exit 0
    }

    # Optional ANSI stripping
    if ($StripAnsi) {
        $text = Remove-AnsiSequences -Text $text
    }

    # Normalize line endings to Windows style (CRLF) for maximum compatibility
    $text = $text -replace "`r`n", "`n" -replace "`r", "`n"
    $text = $text -replace "`n", "`r`n"

    # Write cleaned text back to clipboard
    Set-Clipboard -Value $text

    Write-Host "Clean text successfully placed on the system clipboard."
}
catch {
    Write-Error "Failed to process clipboard: $_"
    exit 1
}
