@echo off
setlocal
cd /d "%~dp0"
set "engine=_engine\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%engine%" (
    echo Godot 4.7.2 fehlt in _engine / Godot 4.7.2 missing from _engine
    pause
    exit /b 1
)
rem Keep the importer independent of the global Godot editor and player saves.
setlocal
set "APPDATA=%CD%\.run\importer"
set "LOCALAPPDATA=%CD%\.run\importer"
if not exist "%APPDATA%" mkdir "%APPDATA%"
"%engine%" --headless --path game --import
if errorlevel 1 (
    pause
    exit /b 1
)
endlocal
"%engine%" --path game %*
if errorlevel 1 pause
