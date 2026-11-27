#!/usr/bin/env python3
"""Unit & integration tests for BeatGrid Studio audio engine."""

import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import numpy as np
import soundfile as sf

import beat_grid_quantizer as bgq


def _make_synth_wav(path: Path, stereo: bool = True, duration_sec: float = 5.5, sr: int = 44100):
    n = int(sr * duration_sec)
    beat_times = [0.60, 1.12, 1.60, 2.13, 2.61, 3.14, 3.62, 4.10, 4.64]
    mono = np.zeros(n, dtype=np.float32)
    for idx, bt in enumerate(beat_times):
        s = int(bt * sr)
        t = np.arange(int(0.05 * sr)) / sr
        freq = 220.0 if idx % 4 == 0 else 150.0
        burst = (0.75 * np.sin(2.0 * np.pi * freq * t) * np.exp(-t * 45.0)).astype(np.float32)
        mono[s : s + len(burst)] += burst
    if stereo:
        audio = np.vstack([mono, mono * 0.9]).T
    else:
        audio = mono
    sf.write(str(path), audio, sr)
    return beat_times


class TestBeatGridQuantizer(unittest.TestCase):
    def setUp(self):
        self.tmpdir = tempfile.TemporaryDirectory()
        self.tmp = Path(self.tmpdir.name)
        self.stereo_wav = self.tmp / "stereo.wav"
        self.mono_wav = self.tmp / "mono.wav"
        self.true_beats = _make_synth_wav(self.stereo_wav, stereo=True)
        _make_synth_wav(self.mono_wav, stereo=False)

    def tearDown(self):
        self.tmpdir.cleanup()

    def test_analyze_audio_in_memory_and_json(self):
        payload = bgq.analyze_audio(self.stereo_wav)
        self.assertEqual(payload["channels"], 2)
        self.assertEqual(payload["sample_rate"], 44100)
        self.assertGreaterEqual(len(payload["beat_times"]), 4)
        self.assertEqual(len(payload["envelope"]), 1600)

        out_json = self.tmp / "analysis.json"
        bgq.analyze_audio_to_json(self.stereo_wav, out_json)
        loaded = json.loads(out_json.read_text(encoding="utf-8"))
        self.assertEqual(loaded["beat_times"], payload["beat_times"])

    def test_build_time_map_no_cumulative_drift(self):
        sr = 44100
        bpm = 128.0  # 60/128 * 44100 = 20671.875 (non-integer)
        beats = np.array([int(round(i * (60.0 / bpm) * sr)) for i in range(400)])
        tm = bgq.build_time_map(beats, total_samples=beats[-1] + sr, sr=sr, target_bpm=bpm, strength=1.0)
        # Last beat target must match exact floating point grid within 1 sample
        expected_last = int(round(399 * (60.0 / bpm) * sr))
        actual_last = dict(tm)[int(beats[-1])]
        self.assertLessEqual(abs(actual_last - expected_last), 1)

    def test_parameter_validation(self):
        with self.assertRaises(ValueError):
            bgq.quantize_audio_file(self.stereo_wav, target_bpm=0)
        with self.assertRaises(ValueError):
            bgq.quantize_audio_file(self.stereo_wav, target_bpm=-120)
        with self.assertRaises(ValueError):
            bgq.quantize_audio_file(self.stereo_wav, beats_per_bar=0)
        with self.assertRaises(ValueError):
            bgq.quantize_audio_file(self.stereo_wav, strength=1.5)
        with self.assertRaises(ValueError):
            bgq.quantize_audio_file(self.stereo_wav, start_bpm_hint=0)

    def test_trim_start_warps_only_once(self):
        out_wav = self.tmp / "trimmed.wav"
        result_json = self.tmp / "result.json"
        logs: list[str] = []
        with mock.patch.object(
            bgq, "warp_piecewise_phase_vocoder", wraps=bgq.warp_piecewise_phase_vocoder
        ) as spy_warp:
            bgq.quantize_audio_file(
                input_path=self.stereo_wav,
                output_path=out_wav,
                target_bpm=120.0,
                trim_to_first_beat=True,
                with_click=True,
                engine="phase_vocoder",
                custom_beat_times=self.true_beats,
                log_callback=logs.append,
                result_json_path=result_json,
            )
            self.assertEqual(spy_warp.call_count, 1)

        self.assertTrue(out_wav.exists())
        self.assertTrue(result_json.exists())
        res = json.loads(result_json.read_text(encoding="utf-8"))
        self.assertEqual(res["output_wav"], str(out_wav))
        self.assertEqual(res["engine_used"], "phase_vocoder")
        self.assertTrue(Path(res["output_csv"]).exists())
        self.assertTrue(Path(res["output_click_wav"]).exists())
        self.assertGreater(len(logs), 3)

        click_audio, _ = sf.read(res["output_click_wav"])
        self.assertLessEqual(float(np.max(np.abs(click_audio))), 0.995)

    def test_rubberband_fallback_when_unavailable(self):
        out_wav = self.tmp / "fallback.wav"
        logs: list[str] = []
        with mock.patch.object(bgq, "has_rubberband", return_value=False):
            bgq.quantize_audio_file(
                input_path=self.mono_wav,
                output_path=out_wav,
                target_bpm=120.0,
                engine="rubberband",
                custom_beat_times=self.true_beats,
                log_callback=logs.append,
            )
        self.assertTrue(out_wav.exists())
        self.assertTrue(any("rubberband non trovato" in m for m in logs))

    def test_click_track_beats_per_bar_one(self):
        click = bgq.generate_click_track([0, 22050, 44100], total_samples=88200, sr=44100, beats_per_bar=1)
        self.assertEqual(click.shape, (88200,))
        self.assertGreater(float(np.max(np.abs(click))), 0.0)

    def test_custom_beats_out_of_range_raises_cleanly(self):
        with self.assertRaises(RuntimeError):
            bgq.quantize_audio_file(
                input_path=self.mono_wav,
                output_path=self.tmp / "oob.wav",
                custom_beat_times=[100.0, 200.0],
                engine="phase_vocoder",
            )


if __name__ == "__main__":
    unittest.main()
