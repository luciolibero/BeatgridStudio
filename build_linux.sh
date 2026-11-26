#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

echo "[1/3] Creazione ambiente virtuale Python su Linux..."
python3 -m venv .venv
source .venv/bin/activate

echo "[2/3] Installazione dipendenze (librosa, soundfile, PySide6, PyInstaller)..."
pip install --upgrade pip
pip install -r requirements.txt pyinstaller

echo "[3/3] Generazione eseguibile Linux standalone (dist/BeatGridStudio_LucioArdito_Linux)..."
pyinstaller --noconfirm --onefile --windowed \
    --name "BeatGridStudio_LucioArdito_Linux" \
    --add-data "beat_grid_quantizer.py:." \
    beatgrid_gui_crossplatform.py

echo "========================================================================"
echo "Completato! Il binario Linux si trova in: dist/BeatGridStudio_LucioArdito_Linux"
echo "========================================================================"
