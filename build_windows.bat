@echo off
setlocal
title Lucio Ardito - BeatGrid Studio (Windows Builder)
cd /d "%~dp0"

echo [1/3] Creazione ambiente virtuale Python...
python -m venv .venv
if errorlevel 1 goto :error
call .venv\Scripts\activate.bat
if errorlevel 1 goto :error

echo [2/3] Installazione dipendenze (librosa, soundfile, PySide6, PyInstaller)...
python -m pip install --upgrade pip
if errorlevel 1 goto :error
pip install -r requirements.txt pyinstaller
if errorlevel 1 goto :error

set "ICON_ARG="
if exist "icon_1024.png" (
    set "ICON_ARG=--add-data icon_1024.png;."
) else if exist "macos_app\icon_1024.png" (
    set "ICON_ARG=--add-data macos_app\icon_1024.png;."
)

echo [3/3] Generazione eseguibile Windows (BeatGridStudio_LucioArdito.exe)...
pyinstaller --noconfirm --onefile --windowed ^
    --name "BeatGridStudio_LucioArdito" ^
    --add-data "beat_grid_quantizer.py;." ^
    %ICON_ARG% ^
    --collect-data librosa ^
    --collect-data soundfile ^
    beatgrid_gui_crossplatform.py
if errorlevel 1 goto :error

echo.
echo ========================================================================
echo Completato! L'eseguibile Windows si trova in: dist\BeatGridStudio_LucioArdito.exe
echo ========================================================================
pause
exit /b 0

:error
echo.
echo ========================================================================
echo [ERRORE] La compilazione non e' andata a buon fine. Controlla i messaggi sopra.
echo ========================================================================
pause
exit /b 1
