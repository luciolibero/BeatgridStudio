# Audio Beat-Grid & Quantizer (`beat_grid_quantizer.py`)

Strumento automatico in Python per **mettere a tempo (Beat-Grid / Audio Warping)** un file musicale `.mp3` o `.wav` con tempo variabile (es. batteria o band registrata dal vivo) allineandolo a un **BPM fisso**, mantenendo invariata l'intonazione (pitch) e l'immagine stereo.

## Come funziona

1. **Analisi dei Transienti e Beat Tracking (`librosa`)**: individua ogni singolo battito del brano e calcola sia il BPM medio reale sia l'oscillazione temporale (min/max/deviazione standard).
2. **Costruzione della Time-Map**: calcola di quanti millisecondi ciascun battito anticipa o ritarda rispetto alla griglia matematica a BPM costante.
3. **Time-Stretching Dinamico (Warping)**: comprime o dilata ciascun intervallo tra i battiti per far coincidere ogni transiente con la griglia, con crossfade automatico anti-click (oppure tramite il motore professionale `rubberband` se installato sul sistema).
4. **Verifica ed Esportazione**:
   - Salva il file audio quantizzato in formato WAV a 24-bit (`<nome>_grid_<BPM>bpm.wav`)
   - Esporta la tabella completa dei battiti e delle correzioni in millisecondi (`.grid.csv`)
   - Opzionalmente (`--click`), genera una seconda traccia con il **Click del Metronomo** sovrapposto per verificare subito a orecchio la precisione della griglia.

---

## Utilizzo Rapido

Dalla cartella `/Users/lucioardito/.gemini/antigravity/scratch/audio-beat-grid`:

### 1. Quantizzazione automatica (rileva da solo il BPM medio più vicino)
```bash
./.venv/bin/python beat_grid_quantizer.py /percorso/del/tuo_brano.mp3 --click
```

### 2. Forzare un BPM specifico (es. 120 BPM) e tagliare il silenzio iniziale
```bash
./.venv/bin/python beat_grid_quantizer.py /percorso/del/tuo_brano.wav --bpm 120 --trim-start --click
```

### 3. Quantizzazione morbida ("Humanize" — es. 75% sulla griglia per non irrigidire troppo il groove)
```bash
./.venv/bin/python beat_grid_quantizer.py /percorso/del/tuo_brano.wav --bpm 120 --strength 0.75
```

---

## Opzioni disponibili

| Parametro | Descrizione | Default |
| :--- | :--- | :--- |
| `input` | File musicale di origine (`.mp3`, `.wav`, `.flac`, `.m4a`) | *(richiesto)* |
| `-o`, `--output` | Percorso del file `.wav` generato | `<input>_grid_<BPM>bpm.wav` |
| `-b`, `--bpm` | BPM fisso della griglia di destinazione | Automatico (BPM medio arrotondato) |
| `--hint-bpm` | Suggerimento di BPM di partenza se il brano è molto lento (<80) o veloce (>160) | `120.0` |
| `-s`, `--strength` | Intensità della quantizzazione da `0.0` (originale) a `1.0` (100% rigido in griglia) | `1.0` |
| `--trim-start` | Taglia eventuale silenzio prima del primo battito (parte esattamente dall'1) | Disattivato |
| `--click` | Crea anche il file `<output>_with_click.wav` con metronomo sovrapposto | Disattivato |
| `--beats-per-bar` | Quarti per battuta per il calcolo delle misure e dell'accento del click | `4` (4/4) |

## (Opzionale) Qualità Studio Superiore con RubberBand + FFmpeg

Lo script funziona già subito con il motore `phase_vocoder` integrato. Se desideri la massima qualità di preservazione dei transienti (pari al Complex/Beats Warp di Ableton Live) e il supporto esteso a tutti i codec audio, puoi installare `rubberband` e `ffmpeg` tramite Homebrew:

```bash
brew install rubberband ffmpeg
```
Lo script rileverà automaticamente `rubberband` e lo userà come motore predefinito (`--engine auto`).
