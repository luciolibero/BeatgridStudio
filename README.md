# Lucio Ardito • BeatGrid Studio v1.3 (macOS, Windows & Linux)

[![Support me on Ko-fi](https://img.shields.io/badge/Ko--fi-Offrimi_un_caff%C3%A8_%2F_Support_Me-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/lucio54341)
[![macOS Native](https://img.shields.io/badge/macOS-SwiftUI_Native-orange?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/luciolibero/BeatgridStudio)
[![Windows](https://img.shields.io/badge/Windows-Qt6_Desktop_.exe-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/luciolibero/BeatgridStudio)
[![Linux](https://img.shields.io/badge/Linux-Qt6_Desktop_Binary-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://github.com/luciolibero/BeatgridStudio)
[![Language](https://img.shields.io/badge/Language-Italiano_%7C_English-blue?style=for-the-badge)](https://github.com/luciolibero/BeatgridStudio)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

Strumento automatico in Python + **Applicazione Desktop bilingue (Italiano / Inglese) per macOS, Windows e Linux** con **Editor Grafico della Forma d'Onda e Marker dei Battiti spostabili a mano** per **mettere a tempo (Beat-Grid / Audio Warping)** un file musicale `.mp3`, `.wav`, `.flac`, `.m4a` o `.aiff` con tempo variabile (es. batteria o band registrata dal vivo) allineandolo a un **BPM fisso**, mantenendo invariata l'intonazione (pitch) e l'immagine stereo.

---

## ☕ Supporta il Progetto su Ko-fi / Support the Project on Ko-fi

Se **BeatGrid Studio** ti è utile per il tuo lavoro musicale o in studio, puoi supportare lo sviluppo offrendomi un caffè su **Ko-fi**:

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/lucio54341)

👉 **[☕ Supporta Lucio Ardito su Ko-fi (ko-fi.com/lucio54341)](https://ko-fi.com/lucio54341)**

---

## ⚙️ Requisiti di Sistema

- **Python 3.12** (consigliato; compatibile con Python 3.10+) con i pacchetti di `requirements.txt`.
- **Opzionale — RubberBand CLI** *(per warping di qualità da studio invece del Phase Vocoder integrato)*:
  - macOS: `brew install rubberband`
  - Ubuntu / Debian: `sudo apt install rubberband-cli`
- **Opzionale — FFmpeg** *(consigliato per leggere file `.m4a` e formati compressi su Linux/Windows)*:
  - macOS: `brew install ffmpeg`
  - Ubuntu / Debian: `sudo apt install libsndfile1 ffmpeg`

---

## 🖥️ Versioni Desktop (macOS, Windows, Linux)

### 🍎 1. macOS (App Nativa SwiftUI con Editor Forma d'Onda)
1. **Prepara l'ambiente Python** nella stessa cartella dell'app (richiesto la prima volta, dato che il bundle macOS usa il motore Python locale):
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```
   *(Puoi anche indicare un interprete personalizzato con la variabile d'ambiente `BEATGRID_PYTHON`.)*
2. Scarica ed estrai **`BeatGrid_Quantizer_macOS_App.zip`** (oppure compila da sorgente con `./build_macos_app.sh`).
3. Apri **`BeatGrid Quantizer.app`**.
   > **Nota macOS Gatekeeper:** l'app è firmata localmente (ad-hoc). Se macOS avvisa che proviene da uno sviluppatore non identificato, fai **Tasto Destro → Apri**, oppure esegui `xattr -cr "BeatGrid Quantizer.app"` nel Terminale.

### 🪟 2. Windows (10 / 11 — 64-bit)
- **Avvio diretto dell'interfaccia grafica Python/Qt6:**
  ```bat
  pip install -r requirements.txt
  python beatgrid_gui_crossplatform.py
  ```
- **Generazione del file `.exe` standalone in un clic:**
  Fai doppio clic su **`build_windows.bat`** (crea automaticamente `dist\BeatGridStudio_LucioArdito.exe`), oppure scarica il binario `.exe` precompilato direttamente dalla scheda **Actions** di questo repository GitHub!

### 🐧 3. Linux (Ubuntu / Debian / Fedora / Arch)
- **Avvio diretto dell'interfaccia grafica Python/Qt6:**
  ```bash
  pip install -r requirements.txt
  python3 beatgrid_gui_crossplatform.py
  ```
- **Generazione del binario Linux standalone in un comando:**
  ```bash
  chmod +x build_linux.sh && ./build_linux.sh
  ```
  (Genera `dist/BeatGridStudio_LucioArdito_Linux`, anch'esso disponibile precompilato nella scheda **Actions** di GitHub).

---

## Come funziona il Motore Audio & Editor Forma d'Onda

1. **Analisi dei Transienti e Beat Tracking (`librosa`)**: individua ogni singolo battito del brano e calcola sia il BPM medio reale sia l'oscillazione temporale (min/max/deviazione standard).
2. **Editor Grafico della Forma d'Onda (Warp Markers)**: visualizza l'inviluppo dell'onda audio e le bandierine di ogni battito (`1.1`, `1.2`, `1.3`, `1.4`…). Puoi trascinare qualsiasi marker col mouse, fare zoom (`1x`–`12x`), cliccare sull'onda per spostare la testina durante l'ascolto, aggiungere nuovi marker con doppio clic o eliminarli con tasto destro (o `⌥+Clic` su macOS).
3. **Time-Stretching Dinamico (Warping)**: comprime o dilata ciascun intervallo tra i battiti per far coincidere ogni transiente con la griglia, con crossfade automatico anti-click (oppure tramite il motore professionale `rubberband` se installato sul sistema).
4. **Verifica ed Esportazione**:
   - Salva il file audio quantizzato in formato WAV a 24-bit (`<nome>_grid_<BPM>bpm.wav`)
   - Esporta la tabella completa dei battiti e delle correzioni in millisecondi (`.grid.csv`)
   - Opzionalmente (`--click`), genera una seconda traccia con il **Click del Metronomo** sovrapposto (con limiter anti-clipping) per verificare subito a orecchio la precisione della griglia.

---

## Utilizzo da Riga di Comando (CLI — su tutti i sistemi operativi)

### 1. Quantizzazione automatica (rileva da solo il BPM medio più vicino)
```bash
python beat_grid_quantizer.py /percorso/del/tuo_brano.mp3 --click
```

### 2. Forzare un BPM specifico (es. 120 BPM) e tagliare il silenzio iniziale
```bash
python beat_grid_quantizer.py /percorso/del/tuo_brano.wav --bpm 120 --trim-start --click
```

### 3. Quantizzazione morbida ("Humanize" — es. 75% sulla griglia per non irrigidire troppo il groove)
```bash
python beat_grid_quantizer.py /percorso/del/tuo_brano.wav --bpm 120 --strength 0.75
```

---

## 🧪 Test Automatici

```bash
python -m unittest discover -s tests -v
```
