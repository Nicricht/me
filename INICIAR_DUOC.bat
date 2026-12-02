@echo off
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0INICIAR_DUOC.ps1"
if errorlevel 1 (
  echo No se pudo iniciar o verificar el entorno.
  pause
  exit /b 1
)
pause
