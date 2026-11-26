#!/usr/bin/env python3
"""
Audio Beat-Grid & Quantizer (Warping automatico e manuale a BPM fisso)
======================================================================
Rileva automaticamente i battiti (beat tracking) di un file MP3 o WAV con tempo
variabile (es. band suonata dal vivo, batteria acustica) oppure accetta i marker
dei battiti posizionati/corretti manualmente sull'onda grafica, e applica un Time-Stretch
dinamico (Warping) per allineare ogni singolo battito a una griglia BPM perfettamente
costante, senza alterare l'intonazione (pitch) del brano.

Funzionalità:
- Modalità Analisi Rapida (`--analyze-json <path.json>`): estrae la forma d'onda
  (inviluppo dei picchi per il rendering grafico fluido) e la lista dei battiti rilevati.
- Modalità Marker Manuali (`--beats-file <path>` o `--beats-sec "0.24,0.76,..."`):
  esegue il warping usando esattamente i marker spostati a mano dall'utente sulla forma d'onda.
- Supporto Stereo e Mono (preserva l'immagine stereo)
- Due motori di Time-Stretching:
    1. 'rubberband' (Qualità studio professionale, se `rubberband` + `pyrubberband` sono installati)
    2. 'phase_vocoder' (Integrato con `librosa`, zero dipendenze esterne, con crossfade anti-click)
- Generazione opzionale di una traccia con Click Metronomo sovrapposto (--click)
- Esportazione dei marcatori della Beat-Grid in CSV (.grid.csv)
"""

import argparse
import csv
import json
import shutil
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
    estimated_bpm = float(np.ndim(tempo) and np.asarray(tempo).item() or tempo)

    beat_samples = librosa.frames_to_samples(beat_frames)
    beat_times = librosa.samples_to_time(beat_samples, sr=sr)

    if len(beat_times) > 2:
        ibis = np.diff(beat_times)
        median_ibi = float(np.median(ibis))
        if median_ibi > 0:
            estimated_bpm = 60.0 / median_ibi

    return estimated_bpm, beat_samples, beat_times


def compute_waveform_envelope(y_mono: np.ndarray, num_bins: int = 1600) -> list[float]:
    """
    Calcola l'inviluppo normalizzato dei picchi (0.0 .. 1.0) suddiviso in `num_bins` colonne
    per disegnare la forma d'onda nell'interfaccia grafica in modo istantaneo.
    """
    total = len(y_mono)
    if total == 0:
        return [0.0] * num_bins
    num_bins = min(num_bins, total)
    edges = np.linspace(0, total, num_bins + 1, dtype=int)
    peaks = np.zeros(num_bins, dtype=np.float32)
    abs_y = np.abs(y_mono)
    for i in range(num_bins):
        seg = abs_y[edges[i] : edges[i + 1]]
        peaks[i] = float(np.max(seg)) if len(seg) > 0 else 0.0
    max_p = float(np.max(peaks))
    if max_p > 1e-6:
        peaks = peaks / max_p
    return [round(float(v), 4) for v in peaks]


def analyze_audio_to_json(
    input_path: Path,
    json_out_path: Path,
    start_bpm_hint: float = 120.0,
    num_bins: int = 1600,
):
    """
    Analizza il file audio, estrae la forma d'onda (envelope) e i battiti rilevati,
    e salva tutto in un file JSON per l'editor grafico interattivo.
    """
    if not input_path.exists():
        raise FileNotFoundError(f"File non trovato: {input_path}")

    y, sr = librosa.load(str(input_path), sr=None, mono=False)
    if y.ndim == 1:
        y = y[np.newaxis, :]
    y_mono = librosa.to_mono(y) if y.shape[0] > 1 else y[0]
    total_samples = y.shape[1]
    duration_sec = total_samples / float(sr)

    estimated_bpm, beat_samples, beat_times = detect_beats(
        y_mono, sr=sr, start_bpm=start_bpm_hint
    )

    if len(beat_times) > 1:
        ibis = np.diff(beat_times)
        inst_bpms = 60.0 / np.clip(ibis, 1e-4, None)
        bpm_min = float(np.min(inst_bpms))
        bpm_max = float(np.max(inst_bpms))
        bpm_std = float(np.std(inst_bpms))
    else:
        bpm_min = bpm_max = estimated_bpm
        bpm_std = 0.0

    envelope = compute_waveform_envelope(y_mono, num_bins=num_bins)

    payload = {
        "file_name": input_path.name,
        "sample_rate": int(sr),
        "channels": int(y.shape[0]),
        "duration_sec": round(float(duration_sec), 5),
        "estimated_bpm": round(float(estimated_bpm), 2),
        "bpm_min": round(bpm_min, 1),
        "bpm_max": round(bpm_max, 1),
        "bpm_std": round(bpm_std, 2),
        "beat_times": [round(float(t), 4) for t in beat_times],
        "envelope": envelope,
    }
    with json_out_path.open("w", encoding="utf-8") as f:
        json.dump(payload, f)
    print(f"Analisi completata: {len(beat_times)} battiti | BPM: {estimated_bpm:.2f} | Durata: {duration_sec:.2f}s")
    return payload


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

    first_beat_target = 0 if align_first_beat_to_zero else first_beat_orig

    time_map = []
    if not align_first_beat_to_zero and first_beat_orig > 0:
        time_map.append((0, 0))

    for i, orig_sample in enumerate(beat_samples):
        orig_sample = int(orig_sample)
        grid_sample = first_beat_target + i * target_ibi_samples
        target_sample = int(round((1.0 - strength) * orig_sample + strength * grid_sample))
        if time_map and target_sample <= time_map[-1][1]:
            target_sample = time_map[-1][1] + 1
        if time_map and orig_sample <= time_map[-1][0]:
            continue
        time_map.append((orig_sample, target_sample))

    last_orig, last_target = time_map[-1]
    if last_orig < total_samples:
        remaining_orig = total_samples - last_orig
        time_map.append((total_samples, last_target + remaining_orig))

    return time_map


def warp_with_rubberband(y: np.ndarray, sr: int, time_map: list[tuple[int, int]]) -> np.ndarray:
    """Usa `pyrubberband.timemap_stretch` per un warping continuo ad altissima qualità."""
    import pyrubberband as pyrb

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
    Motore integrato: allunga/comprime ciascun intervallo tra due battiti tramite Phase Vocoder
    e applica un crossfade tra battiti adiacenti per evitare click sui transienti.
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

        extra_orig = min(xfade_samples, y.shape[1] - s1)
        seg_orig = y[:, s0 : s1 + extra_orig]

        rate = orig_len / float(target_len)
        rate = float(np.clip(rate, 0.5, 2.0))

        stretched_channels = []
        for ch in range(channels):
            st = _stretch_channel_segment(seg_orig[ch], rate=rate)
            stretched_channels.append(st)
        seg_stretched = np.vstack(stretched_channels)

        avail_out = min(seg_stretched.shape[1], total_out_samples - d0)
        if avail_out <= 0:
            continue

        seg_to_write = seg_stretched[:, :avail_out].copy()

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
    """Genera una traccia metronomo allineata alla nuova Beat-Grid."""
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


def parse_custom_beats_sec(beats_file: Path | None, beats_sec_str: str | None) -> list[float] | None:
    """Legge una lista di tempi dei battiti (in secondi) passata da file JSON/TXT o da stringa CSV."""
    raw_times: list[float] = []
    if beats_file is not None and beats_file.exists():
        content = beats_file.read_text(encoding="utf-8").strip()
        if content.startswith("[") or content.startswith("{"):
            data = json.loads(content)
            if isinstance(data, dict) and "beat_times" in data:
                raw_times = [float(x) for x in data["beat_times"]]
            elif isinstance(data, list):
                raw_times = [float(x) for x in data]
        else:
            for token in content.replace("\n", ",").split(","):
                token = token.strip()
                if token:
                    raw_times.append(float(token))
    elif beats_sec_str:
        for token in beats_sec_str.split(","):
            token = token.strip()
            if token:
                raw_times.append(float(token))

    if not raw_times:
        return None
    return sorted(set(t for t in raw_times if t >= 0.0))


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
    custom_beat_times: list[float] | None = None,
):
    if not input_path.exists():
        raise FileNotFoundError(f"File non trovato: {input_path}")

    print(f"1. Caricamento file audio: {input_path.name} ...")
    y, sr = librosa.load(str(input_path), sr=None, mono=False)
    if y.ndim == 1:
        y = y[np.newaxis, :]
    y_mono = librosa.to_mono(y) if y.shape[0] > 1 else y[0]
    total_samples = y.shape[1]
    duration_sec = total_samples / float(sr)
    print(f"   Canali: {y.shape[0]} | Sample Rate: {sr} Hz | Durata: {duration_sec:.2f} s")

    if custom_beat_times and len(custom_beat_times) >= 2:
        print(f"2. Uso Marker Battiti personalizzati dall'Editor Forma d'Onda ({len(custom_beat_times)} marker)...")
        valid_times = [t for t in sorted(custom_beat_times) if 0.0 <= t < duration_sec]
        beat_times = np.array(valid_times, dtype=np.float64)
        beat_samples = np.clip(np.round(beat_times * sr).astype(int), 0, total_samples - 1)
        ibis = np.diff(beat_times)
        median_ibi = float(np.median(ibis))
        estimated_bpm = 60.0 / median_ibi if median_ibi > 0 else start_bpm_hint
    else:
        print("2. Analisi dei transienti e rilevamento battiti (Beat Tracking)...")
        estimated_bpm, beat_samples, beat_times = detect_beats(
            y_mono, sr=sr, start_bpm=start_bpm_hint
        )

    if len(beat_samples) < 2:
        raise RuntimeError("Impossibile rilevare battiti sufficienti nel file audio.")

    if target_bpm is None:
        target_bpm = float(round(estimated_bpm))

    ibis = np.diff(beat_times)
    inst_bpms = 60.0 / np.clip(ibis, 1e-4, None)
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

    peak = float(np.max(np.abs(y_warped)))
    if peak > 0.99:
        y_warped = y_warped * (0.98 / peak)

    print(f"4. Salvataggio file audio quantizzato: {output_path}")
    sf.write(str(output_path), y_warped.T, sr, subtype="PCM_24")

    if export_csv:
        csv_path = output_path.with_suffix(".grid.csv")
        export_grid_csv(csv_path, beat_samples, time_map, sr=sr, beats_per_bar=beats_per_bar)
        print(f"   Tabella Beat-Grid esportata in: {csv_path}")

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
        description="Mette automaticamente o manualmente in griglia BPM (Beat-Grid / Audio Quantize) un file MP3 o WAV."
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
        help="Stima approssimativa iniziale del BPM per guidare il rilevamento (default: 120)",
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
        help="Genera anche un secondo file WAV con il Click del metronomo sovrapposto",
    )
    parser.add_argument(
        "--beats-per-bar",
        type=int,
        default=4,
        help="Battiti per battuta per il calcolo delle misure e l'accento del metronomo (default: 4)",
    )
    parser.add_argument(
        "--engine",
        choices=["auto", "rubberband", "phase_vocoder"],
        default="auto",
        help="Motore di time-stretching (default: auto)",
    )
    parser.add_argument(
        "--analyze-json",
        type=Path,
        default=None,
        help="Esegue solo l'analisi rapida (forma d'onda + battiti) e salva il risultato in JSON",
    )
    parser.add_argument(
        "--beats-file",
        type=Path,
        default=None,
        help="File JSON o TXT contenente i tempi (in secondi) dei marker modificati manualmente",
    )
    parser.add_argument(
        "--beats-sec",
        type=str,
        default=None,
        help="Lista separata da virgole dei tempi (in secondi) dei marker modificati manualmente",
    )

    args = parser.parse_args()

    if args.analyze_json is not None:
        analyze_audio_to_json(
            input_path=args.input,
            json_out_path=args.analyze_json,
            start_bpm_hint=args.hint_bpm,
        )
        return

    custom_beats = parse_custom_beats_sec(args.beats_file, args.beats_sec)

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
        custom_beat_times=custom_beats,
    )


if __name__ == "__main__":
    main()
