$ErrorActionPreference = "Stop"
$shell = New-Object -ComObject WScript.Shell
$path = Join-Path ([Environment]::GetFolderPath("Programs")) "Record Region (dotfiles).lnk"
$shortcut = $shell.CreateShortcut($path)
$shortcut.TargetPath = Join-Path $env:WINDIR "explorer.exe"
$shortcut.Arguments = "ms-screenclip://capture/video?auto-save"
$shortcut.Hotkey = "ALT+SHIFT+P"
$shortcut.Save()

$saved = $shell.CreateShortcut($path)
if (!$saved.Hotkey -or $saved.Hotkey -ne $shortcut.Hotkey -or $saved.Arguments -ne $shortcut.Arguments) {
    throw "Failed to save the screen recording shortcut at $path."
}
