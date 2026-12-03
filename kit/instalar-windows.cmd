@echo off
if not exist "%~dp0instalar-windows.ps1" (echo Descompacte o arquivo .zip primeiro e rode o instalador de dentro da pasta descompactada. & pause & exit /b 1)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar-windows.ps1" %* & pause
