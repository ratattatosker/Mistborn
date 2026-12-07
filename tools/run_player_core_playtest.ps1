$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Godot = Get-Command godot -ErrorAction SilentlyContinue
if (-not $Godot) {
    Write-Error 'Godot was not found in PATH. Install Godot 4.7.x or add it to PATH.'
}
& $Godot.Source --headless --path $Root res://scenes/player_core_playtest.tscn @args
exit $LASTEXITCODE
