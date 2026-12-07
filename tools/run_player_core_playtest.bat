@echo off
setlocal
set ROOT=%~dp0..
where godot >nul 2>&1
if %errorlevel% equ 0 (
  godot --headless --path "%ROOT%" res://scenes/player_core_playtest.tscn %*
  exit /b %errorlevel%
)
echo Godot was not found in PATH.
echo Install Godot 4.7.x or add it to PATH, then run this file again.
exit /b 2
