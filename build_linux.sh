#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

echo "[1/3] Creazione ambiente virtuale Python su Linux..."
python3 -m venv .venv
source .venv/bin/activate

echo "[2/3] Installazione dipendenze (librosa, soundfile, PySide6, PyInstaller)..."
python -m pip install --upgrade pip
pip install -r requirements.txt pyinstaller

ICON_ARGS=()
if [ -f "icon_1024.png" ]; then
    ICON_ARGS=(--add-data "icon_1024.png:.")
elif [ -f "macos_app/icon_1024.png" ]; then
    ICON_ARGS=(--add-data "macos_app/icon_1024.png:.")
fi

echo "[3/3] Generazione eseguibile Linux standalone (dist/BeatGridStudio_LucioArdito_Linux)..."
pyinstaller --noconfirm --onefile --windowed \
    --name "BeatGridStudio_LucioArdito_Linux" \
    --add-data "beat_grid_quantizer.py:." \
    "${ICON_ARGS[@]}" \
    --collect-data librosa \
    --collect-data soundfile \
    beatgrid_gui_crossplatform.py

echo "========================================================================"
echo "Completato! Il binario Linux si trova in: dist/BeatGridStudio_LucioArdito_Linux"
echo "========================================================================"
