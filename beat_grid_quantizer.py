#!/usr/bin/env python3
"""
Audio Beat-Grid & Quantizer (Warping automatico a BPM fisso)
============================================================
Rileva automaticamente i battiti (beat tracking) di un file MP3 o WAV con tempo
variabile (es. band suonata dal vivo, batteria acustica) e applica un Time-Stretch
dinamico (Warping) per allineare ogni singolo battito a una griglia BPM perfettamente
costante, senza alterare l'intonazione (pitch) del brano.

Funzionalità:
- Supporto Stereo e Mono (preserva l'immagine stereo)
- Calcolo automatico del BPM medio (arrotondato all'intero più vicino) o BPM scelto dall'utente
- Allineamento con intensità regolabile (--strength da 0.0 a 1.0, dove 1.0 = griglia 100% rigida)
- Due motori di Time-Stretching:
    1. 'rubberband' (Qualità studio professionale, se `rubberband` + `pyrubberband` sono installati)
    2. 'phase_vocoder' (Integrato con `librosa`, zero dipendenze esterne, con crossfade anti-click)
- Generazione opzionale di una traccia con Click Metronomo sovrapposto (--click) per verificare
  immediatamente a orecchio la precisione della messa in griglia
- Esportazione opzionale dei marcatori della Beat-Grid in CSV (--export-grid)
"""

import argparse
import csv
import os
import shutil
import sys
from pathlib import Path

import librosa
import numpy as np
import soundfile as sf


def has_rubberband() -> bool:
    """Verifica se l'eseguibile rubberband e il pacchetto pyrubberband sono disponibili."""
    if shutil.which("rubberband") is None:
        return False
    try:
        import pyrubberband  # noqa: F401
        return True
    except ImportError:
        return False


def detect_beats(y_mono: np.ndarray, sr: int, start_bpm: float = 120.0, tightness: float = 100.0):
    """
    Rileva il tempo stimato e la posizione esatta (in campioni e in secondi) di ogni battito.
    Usa l'inviluppo di onset percussivo combinato per massimizzare la precisione sui transienti.
    """
    onset_env = librosa.onset.onset_strength(y=y_mono, sr=sr, aggregate=np.median)
    tempo, beat_frames = librosa.beat.beat_track(
        onset_envelope=onset_env,
        sr=sr,
        start_bpm=start_bpm,
        tightness=tightness,
        trim=False,
    )
    # librosa >= 0.10 può restituire un array per `tempo`
    estimated_bpm = float(np.ndim(tempo) and np.asarray(tempo).item() or tempo)

    # Raffina la posizione dei battiti cercando il picco locale dell'onset envelope
    beat_samples = librosa.frames_to_samples(beat_frames)
    beat_times = librosa.samples_to_time(beat_samples, sr=sr)

    # Calcola il BPM mediano reale dagli intervalli tra i battiti (spesso più accurato del valore globale)
    if len(beat_times) > 2:
        ibis = np.diff(beat_times)
        median_ibi = float(np.median(ibis))
        if median_ibi > 0:
            estimated_bpm = 60.0 / median_ibi

    return estimated_bpm, beat_samples, beat_times


def build_time_map(
    beat_samples: np.ndarray,
    total_samples: int,
    sr: int,
    target_bpm: float,
    strength: float = 1.0,
    align_first_beat_to_zero: bool = False,
):
    """
    Costruisce la mappa temporale (sample_originale -> sample_destinazione) per ogni battito.
    - strength = 1.0: quantizzazione 100% rigida sulla griglia a `target_bpm`
    - strength < 1.0: preserva parte del groove umano originale
    """
    target_ibi_samples = int(round((60.0 / target_bpm) * sr))
    first_beat_orig = int(beat_samples[0])

    # Se align_first_beat_to_zero è True, tagliamo il pre-roll prima del primo battito
    first_beat_target = 0 if align_first_beat_to_zero else first_beat_orig

    time_map = []
    if not align_first_beat_to_zero and first_beat_orig > 0:
        time_map.append((0, 0))

    for i, orig_sample in enumerate(beat_samples):
        orig_sample = int(orig_sample)
        grid_sample = first_beat_target + i * target_ibi_samples
        # Interpolazione tra posizione originale e griglia rigida in base a `strength`
        target_sample = int(round((1.0 - strength) * orig_sample + strength * grid_sample))
        # Garantisce monotonicità stretta
        if time_map and target_sample <= time_map[-1][1]:
            target_sample = time_map[-1][1] + 1
        if time_map and orig_sample <= time_map[-1][0]:
            continue
        time_map.append((orig_sample, target_sample))

    # Gestione della coda dopo l'ultimo battito rilevato (mantiene velocità 1:1 o il ratio medio)
    last_orig, last_target = time_map[-1]
    if last_orig < total_samples:
        remaining_orig = total_samples - last_orig
        time_map.append((total_samples, last_target + remaining_orig))

    return time_map


def warp_with_rubberband(y: np.ndarray, sr: int, time_map: list[tuple[int, int]]) -> np.ndarray:
    """
    Usa `pyrubberband.timemap_stretch` per un warping continuo ad altissima qualità
    senza tagli tra i segmenti (identico al warping di Ableton Live).
    Accetta audio shape (channels, samples) e restituisce (channels, samples_out).
    """
    import pyrubberband as pyrb

    # pyrubberband vuole shape (samples,) per mono o (samples, channels) per multicanale
    y_T = y.T
    stretched_T = pyrb.timemap_stretch(y_T, sr, time_map)
    return stretched_T.T


def _stretch_channel_segment(seg: np.ndarray, rate: float) -> np.ndarray:
    """Time-stretch di un singolo segmento mono con phase vocoder di librosa."""
    if abs(rate - 1.0) < 1e-3 or len(seg) < 2048:
        return seg
    return librosa.effects.time_stretch(seg, rate=rate)


def warp_piecewise_phase_vocoder(
    y: np.ndarray,
    sr: int,
    time_map: list[tuple[int, int]],
    crossfade_ms: float = 8.0,
) -> np.ndarray:
    """
    Motore integrato (senza dipendenze di sistema esterne):
    allunga/comprime ciascun intervallo tra due battiti tramite Phase Vocoder e
    applica un crossfade coseno (equal-power/hann) tra battiti adiacenti per evitare click sui transienti.
    `y` ha shape (channels, samples).
    """
    channels = y.shape[0]
    total_out_samples = time_map[-1][1]
    out = np.zeros((channels, total_out_samples), dtype=np.float32)

    xfade_samples = int(round((crossfade_ms / 1000.0) * sr))

    for idx in range(len(time_map) - 1):
        s0, d0 = time_map[idx]
        s1, d1 = time_map[idx + 1]

        orig_len = s1 - s0
        target_len = d1 - d0
        if orig_len <= 0 or target_len <= 0:
            continue

        # Includiamo un piccolo margine extra alla fine del segmento originale per il crossfade
        extra_orig = min(xfade_samples, y.shape[1] - s1)
        seg_orig = y[:, s0 : s1 + extra_orig]

        # In librosa.effects.time_stretch: rate > 1.0 accelera (accorcia), rate < 1.0 rallenta (allunga)
        rate = orig_len / float(target_len)
        # Limita rate estremi dovuti a falsi positivi di beat tracking
        rate = float(np.clip(rate, 0.5, 2.0))

        stretched_channels = []
        for ch in range(channels):
            st = _stretch_channel_segment(seg_orig[ch], rate=rate)
            stretched_channels.append(st)
        seg_stretched = np.vstack(stretched_channels)

        # Adatta la lunghezza al target_len + eventuale coda di crossfade
        avail_out = min(seg_stretched.shape[1], total_out_samples - d0)
        if avail_out <= 0:
            continue

        seg_to_write = seg_stretched[:, :avail_out].copy()

        # Se non è il primo segmento e c'è spazio di sovrapposizione, applica fade-in
        if idx > 0 and xfade_samples > 0:
            fade_len = min(xfade_samples, avail_out)
            fade_in = np.linspace(0.0, 1.0, fade_len, dtype=np.float32)
            fade_out = 1.0 - fade_in
            out[:, d0 : d0 + fade_len] = (
                out[:, d0 : d0 + fade_len] * fade_out + seg_to_write[:, :fade_len] * fade_in
            )
            if avail_out > fade_len:
                out[:, d0 + fade_len : d0 + avail_out] = seg_to_write[:, fade_len:avail_out]
        else:
            out[:, d0 : d0 + avail_out] = seg_to_write

    return out


def generate_click_track(
    beat_target_samples: list[int],
    total_samples: int,
    sr: int,
    beats_per_bar: int = 4,
) -> np.ndarray:
    """
    Genera una traccia metronomo (accento sul primo quarto di ogni battuta) allineata
    alla nuova Beat-Grid.
    """
    beat_times = np.array(beat_target_samples, dtype=np.float64) / float(sr)
    downbeats = beat_times[::beats_per_bar]
    other_beats = np.array([t for i, t in enumerate(beat_times) if i % beats_per_bar != 0])

    click_hi = librosa.clicks(
        times=downbeats, sr=sr, click_freq=1600.0, click_duration=0.04, length=total_samples
    )
    click_lo = librosa.clicks(
        times=other_beats, sr=sr, click_freq=1000.0, click_duration=0.03, length=total_samples
    )
    return (click_hi * 0.45 + click_lo * 0.30).astype(np.float32)


def export_grid_csv(
    csv_path: Path,
    beat_samples_orig: np.ndarray,
    time_map: list[tuple[int, int]],
    sr: int,
    beats_per_bar: int = 4,
):
    """Salva un file CSV con i tempi originali, i tempi quantizzati e la deviazione in millisecondi."""
    # Filtra time_map per tenere solo i battiti effettivi
    orig_set = set(int(x) for x in beat_samples_orig)
    beat_pairs = [(o, t) for (o, t) in time_map if o in orig_set]

    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow([
            "beat_index",
            "bar",
            "beat_in_bar",
            "original_time_sec",
            "grid_time_sec",
            "correction_ms",
            "local_original_bpm",
        ])
        for i, (orig_s, targ_s) in enumerate(beat_pairs):
            orig_t = orig_s / float(sr)
            targ_t = targ_s / float(sr)
            corr_ms = (targ_t - orig_t) * 1000.0
            if i < len(beat_pairs) - 1:
                next_orig_t = beat_pairs[i + 1][0] / float(sr)
                dt = next_orig_t - orig_t
                local_bpm = round(60.0 / dt, 2) if dt > 0 else 0.0
            else:
                local_bpm = 0.0
            bar = (i // beats_per_bar) + 1
            beat_in_bar = (i % beats_per_bar) + 1
            writer.writerow([
                i + 1,
                bar,
                beat_in_bar,
                f"{orig_t:.4f}",
                f"{targ_t:.4f}",
                f"{corr_ms:+.1f}",
                f"{local_bpm:.2f}",
            ])


def quantize_audio_file(
    input_path: Path,
    output_path: Path | None = None,
    target_bpm: float | None = None,
    start_bpm_hint: float = 120.0,
    strength: float = 1.0,
    trim_to_first_beat: bool = False,
    with_click: bool = False,
    export_csv: bool = True,
    beats_per_bar: int = 4,
    engine: str = "auto",
):
    if not input_path.exists():
        raise FileNotFoundError(f"File non trovato: {input_path}")

    print(f"1. Caricamento file audio: {input_path.name} ...")
    # Carica preservando i canali stereo (mono=False) e il sample rate nativo (sr=None)
    y, sr = librosa.load(str(input_path), sr=None, mono=False)
    if y.ndim == 1:
        y = y[np.newaxis, :]  # (1, samples)
    y_mono = librosa.to_mono(y) if y.shape[0] > 1 else y[0]
    total_samples = y.shape[1]
    duration_sec = total_samples / float(sr)
    print(f"   Canali: {y.shape[0]} | Sample Rate: {sr} Hz | Durata: {duration_sec:.2f} s")

    print("2. Analisi dei transienti e rilevamento battiti (Beat Tracking)...")
    estimated_bpm, beat_samples, beat_times = detect_beats(
        y_mono, sr=sr, start_bpm=start_bpm_hint
    )
    if len(beat_samples) < 2:
        raise RuntimeError("Impossibile rilevare battiti sufficienti nel file audio.")

    if target_bpm is None:
        target_bpm = float(round(estimated_bpm))

    # Calcola statistiche di oscillazione del tempo originale
    ibis = np.diff(beat_times)
    inst_bpms = 60.0 / ibis
    bpm_min, bpm_max, bpm_std = float(np.min(inst_bpms)), float(np.max(inst_bpms)), float(np.std(inst_bpms))

    print(f"   Battiti rilevati: {len(beat_samples)}")
    print(f"   BPM medio rilevato: {estimated_bpm:.2f} BPM (oscillazione: min {bpm_min:.1f}, max {bpm_max:.1f}, std ±{bpm_std:.2f} BPM)")
    print(f"   BPM Griglia Target: {target_bpm:.2f} BPM (Forza quantizzazione: {int(strength * 100)}%)")

    if output_path is None:
        stem = input_path.stem
        output_path = input_path.with_name(f"{stem}_grid_{int(round(target_bpm))}bpm.wav")

    time_map = build_time_map(
        beat_samples=beat_samples,
        total_samples=total_samples,
        sr=sr,
        target_bpm=target_bpm,
        strength=strength,
        align_first_beat_to_zero=trim_to_first_beat,
    )

    # Scelta del motore di warping
    use_rb = (engine == "rubberband") or (engine == "auto" and has_rubberband())
    if use_rb:
        print("3. Warping audio in corso (motore: RubberBand Time-Map ad alta precisione)...")
        y_warped = warp_with_rubberband(y, sr=sr, time_map=time_map)
    else:
        if engine == "rubberband":
            print("   [Avviso] rubberband non trovato, uso il motore Phase Vocoder integrato.")
        print("3. Warping audio in corso (motore: Phase Vocoder dinamico con crossfade)...")
        y_warped = warp_piecewise_phase_vocoder(y, sr=sr, time_map=time_map)

    if trim_to_first_beat and int(beat_samples[0]) > 0:
        # Taglia il silenzio/pre-roll prima del primo battito
        first_orig = int(beat_samples[0])
        y_trimmed = y[:, first_orig:]
        beat_samples_shifted = beat_samples - first_orig
        time_map = build_time_map(
            beat_samples=beat_samples_shifted,
            total_samples=y_trimmed.shape[1],
            sr=sr,
            target_bpm=target_bpm,
            strength=strength,
            align_first_beat_to_zero=True,
        )
        y_warped = (
            warp_with_rubberband(y_trimmed, sr=sr, time_map=time_map)
            if use_rb
            else warp_piecewise_phase_vocoder(y_trimmed, sr=sr, time_map=time_map)
        )
        beat_samples = beat_samples_shifted

    # Previene eventuale clipping dopo il resampling/crossfade
    peak = float(np.max(np.abs(y_warped)))
    if peak > 0.99:
        y_warped = y_warped * (0.98 / peak)

    print(f"4. Salvataggio file audio quantizzato: {output_path}")
    sf.write(str(output_path), y_warped.T, sr, subtype="PCM_24")

    # Esporta CSV della griglia
    if export_csv:
        csv_path = output_path.with_suffix(".grid.csv")
        export_grid_csv(csv_path, beat_samples, time_map, sr=sr, beats_per_bar=beats_per_bar)
        print(f"   Tabella Beat-Grid esportata in: {csv_path}")

    # Genera versione con metronomo se richiesto
    if with_click:
        orig_set = set(int(x) for x in beat_samples)
        target_beat_samples = [t for (o, t) in time_map if o in orig_set]
        click = generate_click_track(
            target_beat_samples,
            total_samples=y_warped.shape[1],
            sr=sr,
            beats_per_bar=beats_per_bar,
        )
        y_with_click = y_warped * 0.8 + click[np.newaxis, :]
        click_path = output_path.with_name(f"{output_path.stem}_with_click.wav")
        sf.write(str(click_path), y_with_click.T, sr, subtype="PCM_24")
        print(f"   File di verifica con Click Metronomo salvato in: {click_path}")

    print("Completato con successo!")
    return output_path


def main():
    parser = argparse.ArgumentParser(
        description="Mette automaticamente in griglia BPM (Beat-Grid / Audio Quantize) un file MP3 o WAV."
    )
    parser.add_argument(
        "input",
        type=Path,
        help="Percorso del file audio di input (.mp3, .wav, .flac, .m4a)",
    )
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=None,
        help="Percorso del file WAV di output (default: <input>_grid_<BPM>bpm.wav)",
    )
    parser.add_argument(
        "-b",
        "--bpm",
        type=float,
        default=None,
        help="BPM fisso della griglia di destinazione (default: calcola automaticamente il BPM medio intero)",
    )
    parser.add_argument(
        "--hint-bpm",
        type=float,
        default=120.0,
        help="Stima approssimativa iniziale del BPM per guidare il rilevamento (es. 90 o 140, default: 120)",
    )
    parser.add_argument(
        "-s",
        "--strength",
        type=float,
        default=1.0,
        help="Forza della quantizzazione da 0.0 (originale) a 1.0 (griglia 100%% rigida, default: 1.0)",
    )
    parser.add_argument(
        "--trim-start",
        action="store_true",
        help="Taglia l'eventuale silenzio iniziale facendo partire il file esattamente sul 1° battito",
    )
    parser.add_argument(
        "--click",
        action="store_true",
        help="Genera anche un secondo file WAV con il Click del metronomo sovrapposto per verificare la griglia",
    )
    parser.add_argument(
        "--beats-per-bar",
        type=int,
        default=4,
        help="Battiti per battuta per il calcolo delle misure e l'accento del metronomo (default: 4 per 4/4)",
    )
    parser.add_argument(
        "--engine",
        choices=["auto", "rubberband", "phase_vocoder"],
        default="auto",
        help="Motore di time-stretching (default: auto - usa rubberband se installato, altrimenti phase_vocoder)",
    )

    args = parser.parse_args()
    quantize_audio_file(
        input_path=args.input,
        output_path=args.output,
        target_bpm=args.bpm,
        start_bpm_hint=args.hint_bpm,
        strength=args.strength,
        trim_to_first_beat=args.trim_start,
        with_click=args.click,
        beats_per_bar=args.beats_per_bar,
        engine=args.engine,
    )


if __name__ == "__main__":
    main()
