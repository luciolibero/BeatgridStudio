# Lucio Ardito • BeatGrid Studio (macOS, Windows & Linux)

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=lucioardito%40gmail.com&item_name=Support+Lucio+Ardito+BeatGrid+Studio&currency_code=EUR)
[![macOS Native](https://img.shields.io/badge/macOS-SwiftUI_Native-orange?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/luciolibero/BeatgridStudio)
[![Windows](https://img.shields.io/badge/Windows-Qt6_Desktop_.exe-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/luciolibero/BeatgridStudio)
[![Linux](https://img.shields.io/badge/Linux-Qt6_Desktop_Binary-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://github.com/luciolibero/BeatgridStudio)
[![Language](https://img.shields.io/badge/Language-Italiano_%7C_English-blue?style=for-the-badge)](https://github.com/luciolibero/BeatgridStudio)

Strumento automatico in Python + **Applicazione Desktop bilingue (Italiano / Inglese) per macOS, Windows e Linux** per **mettere a tempo (Beat-Grid / Audio Warping)** un file musicale `.mp3` o `.wav` con tempo variabile (es. batteria o band registrata dal vivo) allineandolo a un **BPM fisso**, mantenendo invariata l'intonazione (pitch) e l'immagine stereo.

---

## ☕ Supporta il Progetto / Support the Project

Se **BeatGrid Studio** ti è utile per il tuo lavoro musicale o in studio, puoi supportare lo sviluppo con una donazione libera su PayPal (**`lucioardito@gmail.com`**):

👉 **[☕ Fai una Donazione con PayPal / Donate via PayPal](https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=lucioardito%40gmail.com&item_name=Support+Lucio+Ardito+BeatGrid+Studio&currency_code=EUR)**

---

## 🖥️ Versioni Desktop (macOS, Windows, Linux)

### 🍎 1. macOS (App Nativa SwiftUI)
- Scarica ed estrai **`BeatGrid_Quantizer_macOS_App.zip`** (oppure compila con `./build_macos_app.sh`).
- Apri **`BeatGrid Quantizer.app`**.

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

## Come funziona il Motore Audio

1. **Analisi dei Transienti e Beat Tracking (`librosa`)**: individua ogni singolo battito del brano e calcola sia il BPM medio reale sia l'oscillazione temporale (min/max/deviazione standard).
2. **Costruzione della Time-Map**: calcola di quanti millisecondi ciascun battito anticipa o ritarda rispetto alla griglia matematica a BPM costante.
3. **Time-Stretching Dinamico (Warping)**: comprime o dilata ciascun intervallo tra i battiti per far coincidere ogni transiente con la griglia, con crossfade automatico anti-click (oppure tramite il motore professionale `rubberband` se installato sul sistema).
4. **Verifica ed Esportazione**:
   - Salva il file audio quantizzato in formato WAV a 24-bit (`<nome>_grid_<BPM>bpm.wav`)
   - Esporta la tabella completa dei battiti e delle correzioni in millisecondi (`.grid.csv`)
   - Opzionalmente (`--click`), genera una seconda traccia con il **Click del Metronomo** sovrapposto per verificare subito a orecchio la precisione della griglia.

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
