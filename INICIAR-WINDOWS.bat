@echo off
rem Clique duas vezes neste arquivo no Windows.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\otimizar-tudo.ps1"
pause
