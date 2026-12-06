@echo off
rem Gera o estrutura.txt com as pastas do ML Launcher (rode na pasta do MLLauncher.exe)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Estrutura.ps1"
echo.
pause
