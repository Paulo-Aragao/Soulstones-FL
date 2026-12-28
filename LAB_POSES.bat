@echo off
set GODOT=C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe
if not exist "%GODOT%" (
  echo Godot nao encontrado em %GODOT%
  echo Abra este arquivo no bloco de notas e corrija o caminho.
  pause
  exit /b 1
)
start "" "%GODOT%" --path "%~dp0." -s tools/lab_poses.gd
