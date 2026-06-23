@echo off
if exist Mario.exe (
    Mario.exe
) else (
    echo [ERROR] Mario.exe not found! Please run build.bat first.
    pause
)
