@echo off
title Lucio Ardito - BeatGrid Studio (Windows Builder)
cd /d "%~dp0"

echo [1/3] Creazione ambiente virtuale Python...
python -m venv .venv
call .venv\Scripts\activate.bat

echo [2/3] Installazione dipendenze (librosa, soundfile, PySide6, PyInstaller)...
pip install --upgrade pip
pip install -r requirements.txt pyinstaller

echo [3/3] Generazione eseguibile Windows (BeatGridStudio_LucioArdito.exe)...
pyinstaller --noconfirm --onefile --windowed --name "BeatGridStudio_LucioArdito" --add-data "beat_grid_quantizer.py;." beatgrid_gui_crossplatform.py

echo.
echo ========================================================================
echo Completato! L'eseguibile Windows si trova in: dist\BeatGridStudio_LucioArdito.exe
echo ========================================================================
pause
