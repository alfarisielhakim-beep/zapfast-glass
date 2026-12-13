@echo off
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0glass.ps1" > "%~dp0glass.log" 2>&1
