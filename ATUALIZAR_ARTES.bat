@echo off
cd /d "%~dp0"
set GODOT=C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe
echo Montando as cartas com as artes novas...
python tools\pixel.py
if errorlevel 1 goto erro
if not exist "%GODOT%" (
  echo Godot nao encontrado em %GODOT%
  goto erro
)
echo Colocando no jogo, espere um pouco...
"%GODOT%" --headless --path . --import >nul 2>&1
if errorlevel 1 goto erro
echo.
echo PRONTO. Abra o JOGAR.bat para ver.
pause
exit /b 0
:erro
echo.
echo NAO DEU CERTO. Leia a mensagem acima.
pause
exit /b 1
