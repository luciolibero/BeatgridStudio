#!/usr/bin/env python3
"""
Lucio Ardito • BeatGrid Studio — Cross-Platform Desktop GUI (Windows, Linux, macOS)
===================================================================================
Applicazione Desktop con interfaccia grafica nativa (PySide6 / Qt6) bilingue (Italiano / English),
Editor Interattivo della Forma d'Onda con Marker dei Battiti spostabili a mano (Drag & Drop),
riproduzione audio integrata, tabella Beat-Grid e pulsante Donazione Ko-fi (https://ko-fi.com/lucio54341).
"""

import csv
import os
import platform
import subprocess
import sys
import webbrowser
from pathlib import Path

import numpy as np
from PySide6.QtCore import QPointF, QRectF, QSettings, Qt, QThread, QUrl, Signal
from PySide6.QtGui import (
    QAction,
    QBrush,
    QColor,
    QDragEnterEvent,
    QDropEvent,
    QFont,
    QFontDatabase,
    QIcon,
    QMouseEvent,
    QPainter,
    QPen,
    QPixmap,
)
from PySide6.QtMultimedia import QAudioOutput, QMediaPlayer
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QComboBox,
    QDoubleSpinBox,
    QFileDialog,
    QFrame,
    QGroupBox,
    QHBoxLayout,
    QHeaderView,
    QLabel,
    QMainWindow,
    QPushButton,
    QScrollArea,
    QSlider,
    QSplitter,
    QTableWidget,
    QTableWidgetItem,
    QTextEdit,
    QVBoxLayout,
    QWidget,
)

from beat_grid_quantizer import analyze_audio, quantize_audio_file

KOFI_DONATE_URL = "https://ko-fi.com/lucio54341"
SUPPORTED_AUDIO_EXTS = {".mp3", ".wav", ".flac", ".m4a", ".aiff", ".aif", ".ogg"}
MIN_MARKER_SPACING_SEC = 0.04

# MARK: - Bilingual Dictionary (IT / EN)

TRANSLATIONS = {
    "it": {
        "window_title": "Lucio Ardito • BeatGrid Studio (Windows / Linux / macOS)",
        "subtitle": "Custom Audio Warping & Beat-Grid Quantizer • Edizione Personale Lucio Ardito",
        "menu_file": "File",
        "menu_open": "Apri File Audio…",
        "menu_quantize": "Metti in Griglia BPM",
        "menu_reveal_wav": "Mostra WAV Quantizzato nella Cartella",
        "menu_exit": "Esci",
        "menu_playback": "Riproduzione",
        "menu_play_orig": "Riproduci / Ferma Originale",
        "menu_play_warped": "Riproduci / Ferma Brano in Griglia",
        "menu_play_click": "Riproduci / Ferma Versione con Click",
        "menu_stop": "Ferma Riproduzione",
        "menu_lang": "Lingua / Language",
        "menu_donate": "☕ Supportami su Ko-fi…",
        "drop_title": "Trascina qui un file .MP3 o .WAV",
        "drop_subtitle": "oppure usa il pulsante a destra per sfogliare il computer",
        "choose_file": "Scegli File Audio…",
        "play_orig": "▶ Ascolta Originale",
        "stop_orig": "⏹ Stop Originale",
        "waveform_group": "Editor Forma d'Onda & Marker Battiti (Trascina le bandierine col mouse)",
        "waveform_help": "• Trascina una bandierina per spostare il battito • Doppio clic per aggiungere • Tasto destro per eliminare",
        "zoom_label": "Zoom:",
        "btn_add_marker": "+ Marker",
        "btn_del_marker": "Elimina Selezionato",
        "btn_reset_markers": "Ripristina Auto",
        "settings_group": "Parametri Beat-Grid & Warping",
        "auto_bpm": "Rileva BPM finale automaticamente (consigliato)",
        "target_bpm": "BPM Target:",
        "time_sig": "Metrica:",
        "strength_label": "Forza Quantizzazione (Griglia):",
        "strength_hint": "100% = griglia matematica rigida • 70-85% = conserva groove umano",
        "trim_start": "Taglia silenzio iniziale (parti sul 1° battito)",
        "gen_click": "Genera anche traccia di verifica con Click Metronomo",
        "btn_quantize": "✨ Metti in Griglia BPM",
        "btn_processing": "⏳ Elaborazione…",
        "metric_bpm": "BPM Rilevato",
        "metric_beats": "Battiti / Marker",
        "metric_var": "Oscillazione Tempo Originale",
        "output_group": "File Generati & Ascolto Immediato",
        "play_warped": "▶ Ascolta in Griglia",
        "stop_warped": "⏹ Stop Brano in Griglia",
        "play_click": "▶ Ascolta con Click Metronomo",
        "stop_click": "⏹ Stop Versione con Click",
        "open_folder": "📂 Apri Cartella File",
        "table_header": "Tabella Beat-Grid & Correzioni ({count} battiti)",
        "col_bar": "Battuta",
        "col_orig": "T. Orig",
        "col_grid": "T. Griglia",
        "col_shift": "Spostamento",
        "col_bpm": "BPM Locale",
        "log_header": "Log di Elaborazione",
        "initial_log": "Trascina un file .mp3 o .wav qui sopra oppure clicca su 'Scegli File Audio…' per iniziare.",
        "selected_log": "File selezionato: {name}\nAnalisi forma d'onda e marker dei battiti in corso...",
        "ready_log": "Forma d'onda pronta per {name}: {count} marker rilevati (~{bpm:.2f} BPM).\nPuoi trascinare i marker a mano sull'onda oppure premere 'Metti in Griglia BPM'.",
        "analyze_error_log": "[ERRORE ANALISI]: Impossibile analizzare {name}.\nDettaglio: {err}",
        "unsupported_file_log": "Formato file non supportato: {name}\nUsa un file audio (.mp3, .wav, .flac, .m4a, .aiff, .ogg).",
        "running_log": "Avvio warping su {name} usando i marker della forma d'onda...\n",
        "footer_left": "Realizzato su misura per Lucio Ardito",
        "donate_btn": "☕ Offrimi un caffè su Ko-fi",
        "footer_right": "BeatGrid Studio v1.3 • Interactive Waveform Edition",
    },
    "en": {
        "window_title": "Lucio Ardito • BeatGrid Studio (Windows / Linux / macOS)",
        "subtitle": "Custom Audio Warping & Beat-Grid Quantizer • Lucio Ardito Personal Edition",
        "menu_file": "File",
        "menu_open": "Open Audio File…",
        "menu_quantize": "Quantize to BPM Grid",
        "menu_reveal_wav": "Show Quantized WAV in Folder",
        "menu_exit": "Exit",
        "menu_playback": "Playback",
        "menu_play_orig": "Play / Stop Original",
        "menu_play_warped": "Play / Stop Quantized Track",
        "menu_play_click": "Play / Stop Click Track",
        "menu_stop": "Stop Playback",
        "menu_lang": "Language / Lingua",
        "menu_donate": "☕ Support me on Ko-fi…",
        "drop_title": "Drag & Drop an .MP3 or .WAV file here",
        "drop_subtitle": "or use the button on the right to browse your computer",
        "choose_file": "Choose Audio File…",
        "play_orig": "▶ Play Original",
        "stop_orig": "⏹ Stop Original",
        "waveform_group": "Waveform & Beat Marker Editor (Drag flags with mouse to adjust beats)",
        "waveform_help": "• Drag a flag to move a beat • Double-click to add • Right-click on a flag to delete",
        "zoom_label": "Zoom:",
        "btn_add_marker": "+ Marker",
        "btn_del_marker": "Delete Selected",
        "btn_reset_markers": "Reset Auto",
        "settings_group": "Beat-Grid & Warping Parameters",
        "auto_bpm": "Auto-detect target BPM (recommended)",
        "target_bpm": "Target BPM:",
        "time_sig": "Time Signature:",
        "strength_label": "Quantize Strength (Grid):",
        "strength_hint": "100% = strict mathematical grid • 70-85% = preserves human groove",
        "trim_start": "Trim initial silence (start on 1st beat)",
        "gen_click": "Also generate verification track with Metronome Click",
        "btn_quantize": "✨ Quantize to BPM Grid",
        "btn_processing": "⏳ Processing…",
        "metric_bpm": "Detected BPM",
        "metric_beats": "Beats / Markers",
        "metric_var": "Original Tempo Variation",
        "output_group": "Generated Files & Instant Playback",
        "play_warped": "▶ Play Quantized",
        "stop_warped": "⏹ Stop Quantized",
        "play_click": "▶ Play with Metronome Click",
        "stop_click": "⏹ Stop Click Version",
        "open_folder": "📂 Show in Folder",
        "table_header": "Beat-Grid & Corrections Table ({count} beats)",
        "col_bar": "Bar",
        "col_orig": "Orig. T",
        "col_grid": "Grid T",
        "col_shift": "Shift",
        "col_bpm": "Local BPM",
        "log_header": "Processing Log",
        "initial_log": "Drag and drop an .mp3 or .wav file above or click 'Choose Audio File…' to begin.",
        "selected_log": "Selected file: {name}\nAnalyzing waveform and beat markers...",
        "ready_log": "Waveform ready for {name}: {count} markers detected (~{bpm:.2f} BPM).\nYou can drag markers by hand on the waveform or click 'Quantize to BPM Grid'.",
        "analyze_error_log": "[ANALYSIS ERROR]: Could not analyze {name}.\nDetails: {err}",
        "unsupported_file_log": "Unsupported file format: {name}\nPlease use an audio file (.mp3, .wav, .flac, .m4a, .aiff, .ogg).",
        "running_log": "Starting warping on {name} using waveform markers...\n",
        "footer_left": "Custom built for Lucio Ardito",
        "donate_btn": "☕ Support me on Ko-fi",
        "footer_right": "BeatGrid Studio v1.3 • Interactive Waveform Edition",
    },
}


# MARK: - Background Worker Threads

class AnalyzeWorker(QThread):
    finished_signal = Signal(int, dict, str)

    def __init__(self, input_path: Path, req_id: int):
        super().__init__()
        self.input_path = input_path
        self.req_id = req_id

    def run(self):
        try:
            payload = analyze_audio(self.input_path)
            self.finished_signal.emit(self.req_id, payload, "")
        except Exception as exc:
            self.finished_signal.emit(self.req_id, {}, str(exc))


class QuantizeWorker(QThread):
    finished_signal = Signal(str, str, str)  # log_output, out_wav_path, error_msg

    def __init__(
        self,
        input_path: Path,
        target_bpm: float | None,
        strength: float,
        trim_start: bool,
        with_click: bool,
        beats_per_bar: int,
        custom_beat_times: list[float] | None,
    ):
        super().__init__()
        self.input_path = input_path
        self.target_bpm = target_bpm
        self.strength = strength
        self.trim_start = trim_start
        self.with_click = with_click
        self.beats_per_bar = beats_per_bar
        self.custom_beat_times = custom_beat_times

    def run(self):
        log_lines: list[str] = []
        try:
            out_path = quantize_audio_file(
                input_path=self.input_path,
                target_bpm=self.target_bpm,
                strength=self.strength,
                trim_to_first_beat=self.trim_start,
                with_click=self.with_click,
                beats_per_bar=self.beats_per_bar,
                custom_beat_times=self.custom_beat_times,
                log_callback=log_lines.append,
            )
            self.finished_signal.emit("\n".join(log_lines), str(out_path), "")
        except Exception as exc:
            self.finished_signal.emit("\n".join(log_lines), "", str(exc))


# MARK: - Interactive Waveform Canvas Widget (Qt6)

class WaveformCanvas(QWidget):
    markers_changed = Signal()
    selection_changed = Signal()
    seek_requested = Signal(float)

    def __init__(self, parent=None):
        super().__init__(parent)
        self.envelope: list[float] = []
        self.duration_sec: float = 0.0
        self.beat_markers: list[float] = []
        self.beats_per_bar: int = 4
        self.selected_idx: int | None = None
        self.dragging_idx: int | None = None
        self.playhead_sec: float = -1.0
        self._wave_pixmap: QPixmap | None = None
        self._mono_font = QFontDatabase.systemFont(QFontDatabase.FixedFont)
        self._mono_font.setPointSize(8)
        self._mono_font.setBold(True)
        self.setMinimumHeight(140)
        self.setMouseTracking(True)

    def set_data(self, envelope: list[float], duration_sec: float, beat_markers: list[float]):
        self.envelope = envelope
        self.duration_sec = duration_sec
        self.beat_markers = list(beat_markers)
        self.selected_idx = None
        self.dragging_idx = None
        self._wave_pixmap = None
        self.selection_changed.emit()
        self.update()

    def resizeEvent(self, event):
        super().resizeEvent(event)
        self._wave_pixmap = None

    def _ensure_wave_pixmap(self) -> QPixmap:
        w = max(1, self.width())
        h = max(1, self.height())
        if (
            self._wave_pixmap is not None
            and self._wave_pixmap.width() == w
            and self._wave_pixmap.height() == h
        ):
            return self._wave_pixmap

        pm = QPixmap(w, h)
        pm.fill(QColor("#11131a"))
        painter = QPainter(pm)
        painter.setRenderHint(QPainter.Antialiasing)
        mid_y = h / 2.0

        # Center horizontal axis
        painter.setPen(QPen(QColor(255, 255, 255, 30), 1))
        painter.drawLine(0, int(mid_y), w, int(mid_y))

        # Waveform envelope bars (cached into pixmap)
        if self.envelope:
            n = len(self.envelope)
            step_x = w / float(n)
            max_amp_h = (h - 32.0) * 0.48
            pen = QPen(QColor(0, 210, 255, 195), max(1.0, step_x * 0.75))
            painter.setPen(pen)
            for i, amp in enumerate(self.envelope):
                x = i * step_x
                bar_h = max(1.5, amp * max_amp_h)
                painter.drawLine(QPointF(x, mid_y - bar_h), QPointF(x, mid_y + bar_h))

        painter.end()
        self._wave_pixmap = pm
        return pm

    def paintEvent(self, event):
        painter = QPainter(self)
        painter.setRenderHint(QPainter.Antialiasing)
        w = self.width()
        h = self.height()

        # Blit cached waveform background
        painter.drawPixmap(0, 0, self._ensure_wave_pixmap())

        # Playhead
        if self.playhead_sec >= 0 and self.duration_sec > 0:
            px = (self.playhead_sec / self.duration_sec) * w
            painter.setPen(QPen(QColor("#00e676"), 2))
            painter.drawLine(QPointF(px, 0), QPointF(px, h))

        # Draggable Beat Markers & Top Flags
        if self.duration_sec > 0:
            painter.setFont(self._mono_font)
            for idx, bt in enumerate(self.beat_markers):
                x = (bt / self.duration_sec) * w
                is_downbeat = (idx % self.beats_per_bar) == 0
                is_selected = idx == self.selected_idx

                if is_selected:
                    color = QColor("#ffee58")
                elif is_downbeat:
                    color = QColor("#ff9800")
                else:
                    color = QColor("#ffb74d")

                line_w = 2.2 if (is_downbeat or is_selected) else 1.3
                painter.setPen(QPen(color, line_w))
                painter.drawLine(QPointF(x, 0), QPointF(x, h))

                # Flag badge at top
                bar_num = (idx // self.beats_per_bar) + 1
                beat_num = (idx % self.beats_per_bar) + 1
                label = f"{bar_num}.{beat_num}"
                flag_rect = QRectF(x - 16, 3, 32, 16)
                painter.setBrush(QBrush(color))
                painter.setPen(QPen(QColor("#ffffff") if is_selected else Qt.NoPen, 1.5))
                painter.drawRoundedRect(flag_rect, 3, 3)

                painter.setPen(QColor("#111217"))
                painter.drawText(flag_rect, Qt.AlignCenter, label)

    def _find_nearest_marker(self, x_pos: float, threshold_px: float = 12.0) -> int | None:
        if self.duration_sec <= 0 or not self.beat_markers:
            return None
        w = float(self.width())
        best_idx = None
        best_dist = threshold_px
        for idx, bt in enumerate(self.beat_markers):
            mx = (bt / self.duration_sec) * w
            dist = abs(mx - x_pos)
            if dist <= best_dist:
                best_dist = dist
                best_idx = idx
        return best_idx

    def mousePressEvent(self, event: QMouseEvent):
        if self.duration_sec <= 0:
            return
        x = event.position().x()
        hit_idx = self._find_nearest_marker(x)
        if event.button() == Qt.RightButton:
            if hit_idx is not None and len(self.beat_markers) > 2:
                self.beat_markers.pop(hit_idx)
                self.selected_idx = None
                self.selection_changed.emit()
                self.markers_changed.emit()
                self.update()
        elif event.button() == Qt.LeftButton:
            self.selected_idx = hit_idx
            self.dragging_idx = hit_idx
            self.selection_changed.emit()
            if hit_idx is None:
                w = float(max(1, self.width()))
                click_t = (max(0.0, min(x, w)) / w) * self.duration_sec
                self.seek_requested.emit(click_t)
            self.update()

    def mouseMoveEvent(self, event: QMouseEvent):
        if self.dragging_idx is not None and self.duration_sec > 0:
            w = float(max(1, self.width()))
            new_t = (max(0.0, min(event.position().x(), w)) / w) * self.duration_sec
            idx = self.dragging_idx
            min_t = self.beat_markers[idx - 1] + MIN_MARKER_SPACING_SEC if idx > 0 else 0.0
            max_t = (
                self.beat_markers[idx + 1] - MIN_MARKER_SPACING_SEC
                if idx < len(self.beat_markers) - 1
                else self.duration_sec - 0.01
            )
            self.beat_markers[idx] = max(min_t, min(new_t, max_t))
            self.markers_changed.emit()
            self.update()

    def mouseReleaseEvent(self, event: QMouseEvent):
        self.dragging_idx = None

    def mouseDoubleClickEvent(self, event: QMouseEvent):
        if self.duration_sec <= 0:
            return
        w = float(max(1, self.width()))
        new_t = (max(0.0, min(event.position().x(), w)) / w) * self.duration_sec
        if any(abs(bt - new_t) < MIN_MARKER_SPACING_SEC for bt in self.beat_markers):
            return
        self.beat_markers.append(new_t)
        self.beat_markers.sort()
        self.selected_idx = self.beat_markers.index(new_t)
        self.selection_changed.emit()
        self.markers_changed.emit()
        self.update()


# MARK: - Main Desktop Window

class BeatGridStudioWindow(QMainWindow):
    def __init__(self):
        super().__init__()
        self._settings = QSettings("LucioArdito", "BeatGridStudio")
        saved_lang = str(self._settings.value("app_language", "it"))
        self.lang = saved_lang if saved_lang in TRANSLATIONS else "it"

        self.input_file: Path | None = None
        self.output_wav: Path | None = None
        self.output_click_wav: Path | None = None
        self.output_csv: Path | None = None
        self.original_auto_markers: list[float] = []
        self._analysis_req_id: int = 0
        self.analyze_worker: AnalyzeWorker | None = None
        self.worker: QuantizeWorker | None = None
        self._retired_workers: list[QThread] = []

        # Audio Player
        self.player = QMediaPlayer()
        self.audio_output = QAudioOutput()
        self.player.setAudioOutput(self.audio_output)
        self.active_track_label = ""
        self.player.playbackStateChanged.connect(self._on_playback_state_changed)
        self.player.positionChanged.connect(self._on_player_position_changed)

        self.setAcceptDrops(True)
        self.setMinimumSize(960, 780)
        self._apply_dark_studio_theme()
        self._build_ui()
        self._build_menus()

        idx = 0 if self.lang == "it" else 1
        self.lang_combo.setCurrentIndex(idx)
        self.retranslate_ui()
        self._update_waveform_buttons()

    def t(self, key: str) -> str:
        return TRANSLATIONS[self.lang].get(key, key)

    def _retire_worker(self, w: QThread | None):
        """Mantiene vivo il riferimento Python finché un QThread precedente non ha terminato."""
        if w is None:
            return
        if w.isRunning():
            self._retired_workers.append(w)

            def _cleanup(_w=w):
                if _w in self._retired_workers:
                    self._retired_workers.remove(_w)
                _w.deleteLater()

            w.finished.connect(_cleanup)
        else:
            w.deleteLater()

    def closeEvent(self, event):
        self.stop_audio()
        for w in [self.analyze_worker, self.worker, *list(self._retired_workers)]:
            if w is not None and w.isRunning():
                w.wait(5000)
        super().closeEvent(event)

    def resizeEvent(self, event):
        super().resizeEvent(event)
        self._update_waveform_width()

    def _apply_dark_studio_theme(self):
        self.setStyleSheet(
            """
            QMainWindow, QWidget {
                background-color: #16171d;
                color: #eceef4;
                font-family: 'Segoe UI', 'Ubuntu', 'Helvetica Neue', sans-serif;
                font-size: 13px;
            }
            QGroupBox {
                border: 1px solid #2c2f3b;
                border-radius: 8px;
                margin-top: 10px;
                padding: 10px;
                background-color: #1d1f27;
                font-weight: bold;
            }
            QGroupBox::title {
                subcontrol-origin: margin;
                left: 12px;
                padding: 0 6px;
                color: #ff9800;
            }
            QPushButton {
                background-color: #2b2e3b;
                border: 1px solid #3d4152;
                border-radius: 6px;
                padding: 6px 14px;
                color: #ffffff;
                font-weight: 600;
            }
            QPushButton:hover {
                background-color: #373b4c;
            }
            QPushButton:disabled {
                background-color: #20222a;
                color: #686c7e;
                border-color: #2a2d38;
            }
            QPushButton#primaryOrange {
                background-color: #ff8c00;
                border-color: #ffa726;
                color: #111217;
                font-weight: bold;
            }
            QPushButton#primaryOrange:hover {
                background-color: #ffa022;
            }
            QPushButton#primaryOrange:disabled {
                background-color: #4a3820;
                color: #887a66;
            }
            QPushButton#greenPlay {
                background-color: #2e7d32;
                border-color: #43a047;
                color: #ffffff;
                font-weight: bold;
            }
            QPushButton#donateBtn {
                background-color: #26211d;
                border: 1px solid #ff9800;
                color: #ffb74d;
                font-weight: bold;
            }
            QTableWidget, QTextEdit {
                background-color: #111217;
                border: 1px solid #2b2e3b;
                border-radius: 6px;
                gridline-color: #232632;
            }
            QHeaderView::section {
                background-color: #21242f;
                color: #ffb74d;
                padding: 5px;
                border: none;
                font-weight: bold;
            }
            """
        )

    def _build_ui(self):
        central = QWidget()
        self.setCentralWidget(central)
        root = QVBoxLayout(central)
        root.setContentsMargins(16, 14, 16, 12)
        root.setSpacing(10)

        # 1. Header
        header_layout = QHBoxLayout()
        title_box = QVBoxLayout()
        title_row = QHBoxLayout()
        self.brand_lbl = QLabel("Lucio Ardito")
        self.brand_lbl.setStyleSheet("font-size: 22px; font-weight: 900; color: #ff9800;")
        dot_lbl = QLabel("•")
        dot_lbl.setStyleSheet("font-size: 20px; color: #7a7f94;")
        self.app_lbl = QLabel("BeatGrid Studio")
        self.app_lbl.setStyleSheet("font-size: 22px; font-weight: 700; color: #ffffff;")
        title_row.addWidget(self.brand_lbl)
        title_row.addWidget(dot_lbl)
        title_row.addWidget(self.app_lbl)
        title_row.addStretch()

        self.subtitle_lbl = QLabel()
        self.subtitle_lbl.setStyleSheet("color: #9ba0b5; font-size: 12px;")
        title_box.addLayout(title_row)
        title_box.addWidget(self.subtitle_lbl)
        header_layout.addLayout(title_box, stretch=1)

        self.lang_combo = QComboBox()
        self.lang_combo.addItem("🇮🇹 Italiano", "it")
        self.lang_combo.addItem("🇬🇧 English", "en")
        self.lang_combo.currentIndexChanged.connect(self._on_lang_combo_changed)
        header_layout.addWidget(self.lang_combo)

        badge_lbl = QLabel("LA Custom Audio Engine")
        badge_lbl.setStyleSheet(
            "background-color: #332411; color: #ffa726; border-radius: 10px; padding: 5px 10px; font-weight: bold; font-size: 11px;"
        )
        header_layout.addWidget(badge_lbl)
        root.addLayout(header_layout)

        # 2. Drop Zone Frame
        self.drop_frame = QFrame()
        self.drop_frame.setStyleSheet(
            "QFrame { background-color: #1d1f27; border: 2px dashed #4a4f64; border-radius: 10px; }"
        )
        drop_layout = QHBoxLayout(self.drop_frame)
        drop_layout.setContentsMargins(14, 10, 14, 10)

        file_info_col = QVBoxLayout()
        self.drop_title_lbl = QLabel()
        self.drop_title_lbl.setStyleSheet("font-size: 15px; font-weight: bold; border: none;")
        self.drop_sub_lbl = QLabel()
        self.drop_sub_lbl.setStyleSheet("color: #9ba0b5; font-size: 12px; border: none;")
        file_info_col.addWidget(self.drop_title_lbl)
        file_info_col.addWidget(self.drop_sub_lbl)
        drop_layout.addLayout(file_info_col, stretch=1)

        self.btn_play_orig = QPushButton()
        self.btn_play_orig.setVisible(False)
        self.btn_play_orig.clicked.connect(self._toggle_play_orig)
        drop_layout.addWidget(self.btn_play_orig)

        self.btn_choose_file = QPushButton()
        self.btn_choose_file.setObjectName("primaryOrange")
        self.btn_choose_file.clicked.connect(self.select_file)
        drop_layout.addWidget(self.btn_choose_file)
        root.addWidget(self.drop_frame)

        # 3. Interactive Waveform & Draggable Beat Markers Group
        self.wave_group = QGroupBox()
        wave_vbox = QVBoxLayout(self.wave_group)

        wave_toolbar = QHBoxLayout()
        self.lbl_zoom = QLabel()
        self.slider_zoom = QSlider(Qt.Horizontal)
        self.slider_zoom.setRange(10, 120)
        self.slider_zoom.setValue(10)
        self.slider_zoom.setFixedWidth(130)
        self.slider_zoom.valueChanged.connect(self._on_zoom_changed)
        self.lbl_zoom_val = QLabel("1.0x")
        self.lbl_zoom_val.setStyleSheet("color: #ff9800; font-weight: bold;")

        self.btn_add_marker = QPushButton()
        self.btn_add_marker.clicked.connect(self._add_marker_center)
        self.btn_del_marker = QPushButton()
        self.btn_del_marker.clicked.connect(self._delete_selected_marker)
        self.btn_reset_markers = QPushButton()
        self.btn_reset_markers.clicked.connect(self._reset_auto_markers)
        self.lbl_wave_help = QLabel()
        self.lbl_wave_help.setStyleSheet("color: #8c91a7; font-size: 11px;")

        wave_toolbar.addWidget(self.lbl_zoom)
        wave_toolbar.addWidget(self.slider_zoom)
        wave_toolbar.addWidget(self.lbl_zoom_val)
        wave_toolbar.addSpacing(12)
        wave_toolbar.addWidget(self.btn_add_marker)
        wave_toolbar.addWidget(self.btn_del_marker)
        wave_toolbar.addWidget(self.btn_reset_markers)
        wave_toolbar.addStretch()
        wave_toolbar.addWidget(self.lbl_wave_help)
        wave_vbox.addLayout(wave_toolbar)

        self.wave_scroll = QScrollArea()
        self.wave_scroll.setWidgetResizable(False)
        self.wave_scroll.setFixedHeight(158)
        self.wave_canvas = WaveformCanvas()
        self.wave_canvas.setFixedSize(880, 140)
        self.wave_canvas.markers_changed.connect(self._on_markers_edited)
        self.wave_canvas.selection_changed.connect(self._update_waveform_buttons)
        self.wave_canvas.seek_requested.connect(self._on_waveform_seek)
        self.wave_scroll.setWidget(self.wave_canvas)
        wave_vbox.addWidget(self.wave_scroll)
        root.addWidget(self.wave_group)

        # 4. Settings Group
        self.settings_group = QGroupBox()
        settings_vbox = QVBoxLayout(self.settings_group)

        top_settings_row = QHBoxLayout()
        self.chk_auto_bpm = QCheckBox()
        self.chk_auto_bpm.setChecked(True)
        self.chk_auto_bpm.toggled.connect(self._on_auto_bpm_toggled)
        top_settings_row.addWidget(self.chk_auto_bpm)

        self.lbl_target_bpm = QLabel()
        self.spin_bpm = QDoubleSpinBox()
        self.spin_bpm.setRange(40.0, 240.0)
        self.spin_bpm.setValue(120.0)
        self.spin_bpm.setDecimals(1)
        self.lbl_target_bpm.setVisible(False)
        self.spin_bpm.setVisible(False)
        top_settings_row.addWidget(self.lbl_target_bpm)
        top_settings_row.addWidget(self.spin_bpm)
        top_settings_row.addStretch()

        self.lbl_time_sig = QLabel()
        self.combo_time_sig = QComboBox()
        self.combo_time_sig.addItem("4/4", 4)
        self.combo_time_sig.addItem("3/4", 3)
        self.combo_time_sig.addItem("6/8 (2)", 2)
        self.combo_time_sig.currentIndexChanged.connect(self._on_time_sig_changed)
        top_settings_row.addWidget(self.lbl_time_sig)
        top_settings_row.addWidget(self.combo_time_sig)
        settings_vbox.addLayout(top_settings_row)

        bot_settings_row = QHBoxLayout()
        strength_col = QVBoxLayout()
        strength_title_row = QHBoxLayout()
        self.lbl_strength = QLabel()
        self.lbl_strength_val = QLabel("100%")
        self.lbl_strength_val.setStyleSheet("color: #ff9800; font-weight: bold;")
        strength_title_row.addWidget(self.lbl_strength)
        strength_title_row.addWidget(self.lbl_strength_val)
        strength_title_row.addStretch()

        self.slider_strength = QSlider(Qt.Horizontal)
        self.slider_strength.setRange(10, 100)
        self.slider_strength.setSingleStep(5)
        self.slider_strength.setValue(100)
        self.slider_strength.valueChanged.connect(
            lambda v: self.lbl_strength_val.setText(f"{v}%")
        )
        self.lbl_strength_hint = QLabel()
        self.lbl_strength_hint.setStyleSheet("color: #8c91a7; font-size: 11px;")
        strength_col.addLayout(strength_title_row)
        strength_col.addWidget(self.slider_strength)
        strength_col.addWidget(self.lbl_strength_hint)
        bot_settings_row.addLayout(strength_col, stretch=1)

        flags_col = QVBoxLayout()
        self.chk_trim_start = QCheckBox()
        self.chk_gen_click = QCheckBox()
        self.chk_gen_click.setChecked(True)
        flags_col.addWidget(self.chk_trim_start)
        flags_col.addWidget(self.chk_gen_click)
        bot_settings_row.addLayout(flags_col, stretch=1)

        self.btn_quantize = QPushButton()
        self.btn_quantize.setObjectName("primaryOrange")
        self.btn_quantize.setMinimumHeight(40)
        self.btn_quantize.setEnabled(False)
        self.btn_quantize.clicked.connect(self.run_quantization)
        bot_settings_row.addWidget(self.btn_quantize)

        settings_vbox.addLayout(bot_settings_row)
        root.addWidget(self.settings_group)

        # 5. Metrics Bar
        metrics_row = QHBoxLayout()
        self.card_bpm_title, self.card_bpm_val, frame1 = self._create_metric_card()
        self.card_beats_title, self.card_beats_val, frame2 = self._create_metric_card()
        self.card_var_title, self.card_var_val, frame3 = self._create_metric_card()
        metrics_row.addWidget(frame1)
        metrics_row.addWidget(frame2)
        metrics_row.addWidget(frame3)
        root.addLayout(metrics_row)

        # 6. Output Actions Group
        self.output_group = QGroupBox()
        self.output_group.setVisible(False)
        out_row = QHBoxLayout(self.output_group)

        self.btn_play_warped = QPushButton()
        self.btn_play_warped.setObjectName("greenPlay")
        self.btn_play_warped.clicked.connect(self._toggle_play_warped)
        out_row.addWidget(self.btn_play_warped)

        self.btn_play_click = QPushButton()
        self.btn_play_click.clicked.connect(self._toggle_play_click)
        out_row.addWidget(self.btn_play_click)

        self.btn_open_folder = QPushButton()
        self.btn_open_folder.clicked.connect(self.reveal_output_in_folder)
        out_row.addWidget(self.btn_open_folder)
        out_row.addStretch()
        root.addWidget(self.output_group)

        # 7. Bottom Splitter (Table + Log)
        splitter = QSplitter(Qt.Horizontal)

        left_widget = QWidget()
        left_vbox = QVBoxLayout(left_widget)
        left_vbox.setContentsMargins(0, 0, 6, 0)
        self.lbl_table_header = QLabel()
        self.lbl_table_header.setStyleSheet("font-weight: bold; color: #9ba0b5;")
        self.table = QTableWidget(0, 6)
        self.table.horizontalHeader().setSectionResizeMode(QHeaderView.Stretch)
        self.table.verticalHeader().setVisible(False)
        self.table.setEditTriggers(QTableWidget.NoEditTriggers)
        left_vbox.addWidget(self.lbl_table_header)
        left_vbox.addWidget(self.table)

        right_widget = QWidget()
        right_vbox = QVBoxLayout(right_widget)
        right_vbox.setContentsMargins(6, 0, 0, 0)
        self.lbl_log_header = QLabel()
        self.lbl_log_header.setStyleSheet("font-weight: bold; color: #9ba0b5;")
        self.txt_log = QTextEdit()
        self.txt_log.setReadOnly(True)
        log_font = QFontDatabase.systemFont(QFontDatabase.FixedFont)
        log_font.setPointSize(11)
        self.txt_log.setFont(log_font)
        right_vbox.addWidget(self.lbl_log_header)
        right_vbox.addWidget(self.txt_log)

        splitter.addWidget(left_widget)
        splitter.addWidget(right_widget)
        splitter.setSizes([540, 340])
        root.addWidget(splitter, stretch=1)

        # 8. Footer + Ko-fi Donate
        footer_row = QHBoxLayout()
        self.lbl_footer_left = QLabel()
        self.lbl_footer_left.setStyleSheet("color: #7c8196; font-size: 11px;")
        self.btn_donate = QPushButton()
        self.btn_donate.setObjectName("donateBtn")
        self.btn_donate.clicked.connect(self.open_kofi_donation)
        self.lbl_footer_right = QLabel()
        self.lbl_footer_right.setStyleSheet("color: #7c8196; font-size: 11px;")

        footer_row.addWidget(self.lbl_footer_left)
        footer_row.addStretch()
        footer_row.addWidget(self.btn_donate)
        footer_row.addStretch()
        footer_row.addWidget(self.lbl_footer_right)
        root.addLayout(footer_row)

    def _create_metric_card(self):
        frame = QFrame()
        frame.setStyleSheet(
            "QFrame { background-color: #1d1f27; border: 1px solid #2b2e3b; border-radius: 8px; padding: 6px; }"
        )
        vbox = QVBoxLayout(frame)
        title = QLabel("—")
        title.setStyleSheet("color: #9ba0b5; font-size: 11px; border: none;")
        val = QLabel("—")
        val.setStyleSheet("color: #ffffff; font-size: 15px; font-weight: bold; border: none;")
        vbox.addWidget(title)
        vbox.addWidget(val)
        return title, val, frame

    def _build_menus(self):
        menubar = self.menuBar()
        self.menu_file = menubar.addMenu("")
        self.act_open = QAction(self)
        self.act_open.setShortcut("Ctrl+O")
        self.act_open.triggered.connect(self.select_file)
        self.act_quantize = QAction(self)
        self.act_quantize.setShortcut("Ctrl+R")
        self.act_quantize.setEnabled(False)
        self.act_quantize.triggered.connect(self.run_quantization)
        self.act_reveal = QAction(self)
        self.act_reveal.setEnabled(False)
        self.act_reveal.triggered.connect(self.reveal_output_in_folder)
        self.act_exit = QAction(self)
        self.act_exit.setShortcut("Ctrl+Q")
        self.act_exit.triggered.connect(self.close)

        self.menu_file.addAction(self.act_open)
        self.menu_file.addAction(self.act_quantize)
        self.menu_file.addSeparator()
        self.menu_file.addAction(self.act_reveal)
        self.menu_file.addSeparator()
        self.menu_file.addAction(self.act_exit)

        self.menu_playback = menubar.addMenu("")
        self.act_play_orig = QAction(self)
        self.act_play_orig.setShortcut("Ctrl+1")
        self.act_play_orig.setEnabled(False)
        self.act_play_orig.triggered.connect(self._toggle_play_orig)
        self.act_play_warped = QAction(self)
        self.act_play_warped.setShortcut("Ctrl+2")
        self.act_play_warped.setEnabled(False)
        self.act_play_warped.triggered.connect(self._toggle_play_warped)
        self.act_play_click = QAction(self)
        self.act_play_click.setShortcut("Ctrl+3")
        self.act_play_click.setEnabled(False)
        self.act_play_click.triggered.connect(self._toggle_play_click)
        self.act_stop = QAction(self)
        self.act_stop.triggered.connect(self.stop_audio)

        self.menu_playback.addAction(self.act_play_orig)
        self.menu_playback.addAction(self.act_play_warped)
        self.menu_playback.addAction(self.act_play_click)
        self.menu_playback.addSeparator()
        self.menu_playback.addAction(self.act_stop)

        self.menu_lang = menubar.addMenu("")
        self.act_lang_it = QAction("🇮🇹 Italiano", self)
        self.act_lang_it.triggered.connect(lambda: self.set_language("it"))
        self.act_lang_en = QAction("🇬🇧 English", self)
        self.act_lang_en.triggered.connect(lambda: self.set_language("en"))
        self.act_donate = QAction(self)
        self.act_donate.triggered.connect(self.open_kofi_donation)

        self.menu_lang.addAction(self.act_lang_it)
        self.menu_lang.addAction(self.act_lang_en)
        self.menu_lang.addSeparator()
        self.menu_lang.addAction(self.act_donate)

    def set_language(self, lang_code: str):
        if lang_code not in TRANSLATIONS:
            return
        self.lang = lang_code
        self._settings.setValue("app_language", lang_code)
        idx = 0 if lang_code == "it" else 1
        if self.lang_combo.currentIndex() != idx:
            self.lang_combo.setCurrentIndex(idx)
        self.retranslate_ui()

    def _on_lang_combo_changed(self, idx: int):
        code = self.lang_combo.itemData(idx)
        if code and code != self.lang:
            self.lang = code
            self._settings.setValue("app_language", code)
            self.retranslate_ui()

    def retranslate_ui(self):
        self.setWindowTitle(self.t("window_title"))
        self.subtitle_lbl.setText(self.t("subtitle"))

        self.menu_file.setTitle(self.t("menu_file"))
        self.act_open.setText(self.t("menu_open"))
        self.act_quantize.setText(self.t("menu_quantize"))
        self.act_reveal.setText(self.t("menu_reveal_wav"))
        self.act_exit.setText(self.t("menu_exit"))

        self.menu_playback.setTitle(self.t("menu_playback"))
        self.act_play_orig.setText(self.t("menu_play_orig"))
        self.act_play_warped.setText(self.t("menu_play_warped"))
        self.act_play_click.setText(self.t("menu_play_click"))
        self.act_stop.setText(self.t("menu_stop"))

        self.menu_lang.setTitle(self.t("menu_lang"))
        self.act_donate.setText(self.t("menu_donate"))

        if self.input_file is None:
            self.drop_title_lbl.setText(self.t("drop_title"))
            self.drop_sub_lbl.setText(self.t("drop_subtitle"))
        self.btn_choose_file.setText(self.t("choose_file"))

        self.wave_group.setTitle(self.t("waveform_group"))
        self.lbl_zoom.setText(self.t("zoom_label"))
        self.btn_add_marker.setText(self.t("btn_add_marker"))
        self.btn_del_marker.setText(self.t("btn_del_marker"))
        self.btn_reset_markers.setText(self.t("btn_reset_markers"))
        self.lbl_wave_help.setText(self.t("waveform_help"))

        self.settings_group.setTitle(self.t("settings_group"))
        self.chk_auto_bpm.setText(self.t("auto_bpm"))
        self.lbl_target_bpm.setText(self.t("target_bpm"))
        self.lbl_time_sig.setText(self.t("time_sig"))
        self.lbl_strength.setText(self.t("strength_label"))
        self.lbl_strength_hint.setText(self.t("strength_hint"))
        self.chk_trim_start.setText(self.t("trim_start"))
        self.chk_gen_click.setText(self.t("gen_click"))

        is_running = self.worker is not None and self.worker.isRunning()
        self.btn_quantize.setText(
            self.t("btn_processing") if is_running else self.t("btn_quantize")
        )

        self.card_bpm_title.setText(self.t("metric_bpm"))
        self.card_beats_title.setText(self.t("metric_beats"))
        self.card_var_title.setText(self.t("metric_var"))

        self.output_group.setTitle(self.t("output_group"))
        self.btn_open_folder.setText(self.t("open_folder"))
        self._update_play_buttons_text()

        self.lbl_table_header.setText(
            self.t("table_header").format(count=self.table.rowCount())
        )
        self.table.setHorizontalHeaderLabels([
            "#",
            self.t("col_bar"),
            self.t("col_orig"),
            self.t("col_grid"),
            self.t("col_shift"),
            self.t("col_bpm"),
        ])
        self.lbl_log_header.setText(self.t("log_header"))

        if self.input_file is None and not is_running:
            self.txt_log.setPlainText(self.t("initial_log"))

        self.lbl_footer_left.setText(self.t("footer_left"))
        self.btn_donate.setText(self.t("donate_btn"))
        self.lbl_footer_right.setText(self.t("footer_right"))

    # MARK: - Waveform Controls

    def _update_waveform_width(self):
        zoom = self.slider_zoom.value() / 10.0
        base_w = max(600, self.wave_scroll.viewport().width())
        self.wave_canvas.setFixedWidth(int(base_w * zoom))
        self.wave_canvas.update()

    def _on_zoom_changed(self, val: int):
        zoom = val / 10.0
        self.lbl_zoom_val.setText(f"{zoom:.1f}x")
        self._update_waveform_width()

    def _on_time_sig_changed(self, _idx: int):
        self.wave_canvas.beats_per_bar = int(self.combo_time_sig.currentData())
        self.wave_canvas.update()

    def _update_waveform_buttons(self):
        has_audio = self.wave_canvas.duration_sec > 0
        self.btn_add_marker.setEnabled(has_audio)
        self.btn_del_marker.setEnabled(
            self.wave_canvas.selected_idx is not None and len(self.wave_canvas.beat_markers) > 2
        )
        self.btn_reset_markers.setEnabled(bool(self.original_auto_markers))

    def _on_waveform_seek(self, time_sec: float):
        if (
            self.player.playbackState() == QMediaPlayer.PlayingState
            and self.active_track_label == "orig"
        ):
            self.player.setPosition(int(time_sec * 1000))

    def _add_marker_center(self):
        dur = self.wave_canvas.duration_sec
        if dur <= 0:
            return
        if (
            self.player.playbackState() == QMediaPlayer.PlayingState
            and self.active_track_label == "orig"
            and self.wave_canvas.playhead_sec > 0
        ):
            base_t = self.wave_canvas.playhead_sec
        else:
            base_t = dur * 0.5

        # Trova il punto libero più vicino se esiste già un marker in quella posizione
        candidate = None
        for offset in (0.0, 0.1, -0.1, 0.2, -0.2, 0.35, -0.35):
            t = max(0.01, min(base_t + offset, dur - 0.01))
            if not any(abs(bt - t) < MIN_MARKER_SPACING_SEC for bt in self.wave_canvas.beat_markers):
                candidate = t
                break
        if candidate is None:
            return

        self.wave_canvas.beat_markers.append(candidate)
        self.wave_canvas.beat_markers.sort()
        self.wave_canvas.selected_idx = self.wave_canvas.beat_markers.index(candidate)
        self._update_waveform_buttons()
        self._on_markers_edited()
        self.wave_canvas.update()

    def _delete_selected_marker(self):
        idx = self.wave_canvas.selected_idx
        if idx is not None and len(self.wave_canvas.beat_markers) > 2:
            self.wave_canvas.beat_markers.pop(idx)
            self.wave_canvas.selected_idx = None
            self._update_waveform_buttons()
            self._on_markers_edited()
            self.wave_canvas.update()

    def _reset_auto_markers(self):
        if self.original_auto_markers:
            self.wave_canvas.beat_markers = list(self.original_auto_markers)
            self.wave_canvas.selected_idx = None
            self._update_waveform_buttons()
            self._on_markers_edited()
            self.wave_canvas.update()

    def _on_markers_edited(self):
        markers = self.wave_canvas.beat_markers
        self.card_beats_val.setText(str(len(markers)))
        if len(markers) >= 2:
            ibis = np.diff(markers)
            ibis = ibis[ibis >= MIN_MARKER_SPACING_SEC]
            if len(ibis) > 0:
                med_bpm = float(60.0 / np.median(ibis))
                bpms = 60.0 / ibis
                self.card_bpm_val.setText(f"{med_bpm:.2f} BPM")
                self.card_var_val.setText(
                    f"min {np.min(bpms):.1f}, max {np.max(bpms):.1f}, std ±{np.std(bpms):.2f} BPM"
                )
        self._update_waveform_buttons()

    # MARK: - Drag & Drop and File Selection

    def dragEnterEvent(self, event: QDragEnterEvent):
        if event.mimeData().hasUrls():
            event.acceptProposedAction()

    def dropEvent(self, event: QDropEvent):
        urls = event.mimeData().urls()
        if urls:
            local_path = Path(urls[0].toLocalFile())
            if local_path.is_file():
                if local_path.suffix.lower() in SUPPORTED_AUDIO_EXTS:
                    self.set_input_file(local_path)
                else:
                    self.txt_log.setPlainText(
                        self.t("unsupported_file_log").format(name=local_path.name)
                    )

    def select_file(self):
        file_path, _ = QFileDialog.getOpenFileName(
            self,
            self.t("choose_file"),
            "",
            "Audio Files (*.mp3 *.wav *.flac *.m4a *.aiff *.aif *.ogg);;All Files (*)",
        )
        if file_path:
            self.set_input_file(Path(file_path))

    def set_input_file(self, path: Path):
        self.stop_audio()
        self.input_file = path
        self.output_wav = None
        self.output_click_wav = None
        self.output_csv = None
        self.original_auto_markers = []
        self.output_group.setVisible(False)
        self.table.setRowCount(0)
        self.wave_canvas.set_data([], 0.0, [])

        self.drop_title_lbl.setText(path.name)
        self.drop_sub_lbl.setText(str(path.parent))
        self.btn_play_orig.setVisible(True)
        self.btn_quantize.setEnabled(False)
        self.act_quantize.setEnabled(False)
        self.act_play_orig.setEnabled(True)
        self.act_play_warped.setEnabled(False)
        self.act_play_click.setEnabled(False)
        self.act_reveal.setEnabled(False)

        self.card_bpm_val.setText("—")
        self.card_beats_val.setText("—")
        self.card_var_val.setText("—")
        self.txt_log.setPlainText(self.t("selected_log").format(name=path.name))
        self._update_play_buttons_text()
        self._update_waveform_buttons()

        self._analysis_req_id += 1
        req_id = self._analysis_req_id
        self._retire_worker(self.analyze_worker)
        self.analyze_worker = AnalyzeWorker(path, req_id)
        self.analyze_worker.finished_signal.connect(self._on_analyze_finished)
        self.analyze_worker.start()

    def _on_analyze_finished(self, req_id: int, payload: dict, err: str):
        if req_id != self._analysis_req_id:
            return
        if err or not payload:
            self.btn_quantize.setEnabled(False)
            self.act_quantize.setEnabled(False)
            name = self.input_file.name if self.input_file else ""
            self.txt_log.setPlainText(
                self.t("analyze_error_log").format(name=name, err=err or "Unknown error")
            )
            return

        self.btn_quantize.setEnabled(True)
        self.act_quantize.setEnabled(True)
        env = payload.get("envelope", [])
        dur = float(payload.get("duration_sec", 0.0))
        beats = payload.get("beat_times", [])
        est_bpm = float(payload.get("estimated_bpm", 120.0))
        self.original_auto_markers = list(beats)
        if 40.0 <= est_bpm <= 240.0:
            self.spin_bpm.setValue(round(est_bpm))
        self.wave_canvas.set_data(env, dur, beats)
        self._update_waveform_width()
        self._on_markers_edited()
        if self.input_file is not None:
            self.txt_log.setPlainText(
                self.t("ready_log").format(
                    name=self.input_file.name, count=len(beats), bpm=est_bpm
                )
            )

    def _on_auto_bpm_toggled(self, checked: bool):
        self.lbl_target_bpm.setVisible(not checked)
        self.spin_bpm.setVisible(not checked)

    # MARK: - Quantization Execution

    def run_quantization(self):
        if self.input_file is None:
            return
        self.stop_audio()
        self.btn_quantize.setEnabled(False)
        self.act_quantize.setEnabled(False)
        self.btn_quantize.setText(self.t("btn_processing"))
        self.txt_log.setPlainText(
            self.t("running_log").format(name=self.input_file.name)
        )

        target_bpm = None if self.chk_auto_bpm.isChecked() else float(self.spin_bpm.value())
        strength = self.slider_strength.value() / 100.0
        beats_per_bar = int(self.combo_time_sig.currentData())
        custom_beats = (
            list(self.wave_canvas.beat_markers)
            if len(self.wave_canvas.beat_markers) >= 2
            else None
        )

        self._retire_worker(self.worker)
        self.worker = QuantizeWorker(
            input_path=self.input_file,
            target_bpm=target_bpm,
            strength=strength,
            trim_start=self.chk_trim_start.isChecked(),
            with_click=self.chk_gen_click.isChecked(),
            beats_per_bar=beats_per_bar,
            custom_beat_times=custom_beats,
        )
        self.worker.finished_signal.connect(self._on_quantize_finished)
        self.worker.start()

    def _on_quantize_finished(self, log_output: str, out_wav_str: str, err_msg: str):
        self.btn_quantize.setEnabled(True)
        self.act_quantize.setEnabled(True)
        self.btn_quantize.setText(self.t("btn_quantize"))

        if err_msg:
            self.txt_log.setPlainText(log_output + f"\n[ERRORE / ERROR]: {err_msg}")
            return

        self.txt_log.setPlainText(log_output)
        self._parse_log_metrics(log_output)

        if out_wav_str:
            self.output_wav = Path(out_wav_str)
            csv_candidate = self.output_wav.with_suffix(".grid.csv")
            click_candidate = self.output_wav.with_name(
                f"{self.output_wav.stem}_with_click.wav"
            )
            if csv_candidate.exists():
                self.output_csv = csv_candidate
                self._load_csv_into_table(csv_candidate)
            if click_candidate.exists():
                self.output_click_wav = click_candidate
                self.btn_play_click.setVisible(True)
                self.act_play_click.setEnabled(True)
            else:
                self.output_click_wav = None
                self.btn_play_click.setVisible(False)
                self.act_play_click.setEnabled(False)

            self.output_group.setVisible(True)
            self.act_play_warped.setEnabled(True)
            self.act_reveal.setEnabled(True)
            self._update_play_buttons_text()

    def _parse_log_metrics(self, text: str):
        for line in text.splitlines():
            s = line.strip()
            if s.startswith("Battiti rilevati:"):
                self.card_beats_val.setText(s.replace("Battiti rilevati:", "").strip())
            elif s.startswith("BPM medio rilevato:"):
                if "(" in s:
                    main_p, var_p = s.split("(", 1)
                    self.card_bpm_val.setText(
                        main_p.replace("BPM medio rilevato:", "").strip()
                    )
                    self.card_var_val.setText(
                        var_p.rstrip(")").replace("oscillazione: ", "").strip()
                    )
                else:
                    self.card_bpm_val.setText(
                        s.replace("BPM medio rilevato:", "").strip()
                    )

    def _load_csv_into_table(self, csv_path: Path):
        self.table.setRowCount(0)
        with csv_path.open("r", encoding="utf-8") as f:
            reader = csv.reader(f)
            rows = list(reader)
        if len(rows) <= 1:
            return
        data_rows = rows[1:]
        self.table.setRowCount(len(data_rows))
        for r_idx, cols in enumerate(data_rows):
            if len(cols) < 7:
                continue
            vals = [
                cols[0],
                f"{cols[1]}.{cols[2]}",
                f"{cols[3]} s",
                f"{cols[4]} s",
                f"{cols[5]} ms",
                cols[6],
            ]
            for c_idx, val in enumerate(vals):
                item = QTableWidgetItem(val)
                item.setTextAlignment(Qt.AlignCenter)
                if c_idx == 4:
                    item.setForeground(
                        QColor("#64b5f6") if val.startswith("-") else QColor("#ffb74d")
                    )
                self.table.setItem(r_idx, c_idx, item)
        self.lbl_table_header.setText(
            self.t("table_header").format(count=len(data_rows))
        )

    # MARK: - Audio Playback & OS Folder Reveal

    def _toggle_play(self, path: Path | None, label: str):
        if path is None or not path.exists():
            return
        if (
            self.player.playbackState() == QMediaPlayer.PlayingState
            and self.active_track_label == label
        ):
            self.stop_audio()
            return
        self.stop_audio()
        self.active_track_label = label
        self.player.setSource(QUrl.fromLocalFile(str(path)))
        self.audio_output.setVolume(1.0)
        self.player.play()
        self._update_play_buttons_text()

    def _toggle_play_orig(self):
        self._toggle_play(self.input_file, "orig")

    def _toggle_play_warped(self):
        self._toggle_play(self.output_wav, "warped")

    def _toggle_play_click(self):
        self._toggle_play(self.output_click_wav, "click")

    def stop_audio(self):
        self.player.stop()
        # Rilascia esplicitamente il file handle (evita WinError 32 su Windows alla riscrittura)
        self.player.setSource(QUrl())
        self.active_track_label = ""
        self.wave_canvas.playhead_sec = -1.0
        self.wave_canvas.update()
        self._update_play_buttons_text()

    def _on_playback_state_changed(self, state):
        if state == QMediaPlayer.StoppedState:
            self.active_track_label = ""
            self.wave_canvas.playhead_sec = -1.0
            self.wave_canvas.update()
        self._update_play_buttons_text()

    def _on_player_position_changed(self, pos_ms: int):
        if self.active_track_label == "orig":
            self.wave_canvas.playhead_sec = pos_ms / 1000.0
            self.wave_canvas.update()

    def _update_play_buttons_text(self):
        playing = self.player.playbackState() == QMediaPlayer.PlayingState
        self.btn_play_orig.setText(
            self.t("stop_orig")
            if (playing and self.active_track_label == "orig")
            else self.t("play_orig")
        )
        self.btn_play_warped.setText(
            self.t("stop_warped")
            if (playing and self.active_track_label == "warped")
            else self.t("play_warped")
        )
        self.btn_play_click.setText(
            self.t("stop_click")
            if (playing and self.active_track_label == "click")
            else self.t("play_click")
        )

    def reveal_output_in_folder(self):
        target = self.output_wav or self.input_file
        if target is None:
            return
        folder = str(target.parent)
        sys_name = platform.system()
        if sys_name == "Windows":
            if target.exists():
                subprocess.Popen(["explorer", f"/select,{target}"])
            else:
                os.startfile(folder)  # type: ignore[attr-defined]
        elif sys_name == "Darwin":
            subprocess.Popen(["open", "-R", str(target)])
        else:
            subprocess.Popen(["xdg-open", folder])

    def open_kofi_donation(self):
        webbrowser.open(KOFI_DONATE_URL)


def _find_icon_path() -> Path | None:
    base_dirs: list[Path] = []
    if getattr(sys, "_MEIPASS", None):
        base_dirs.append(Path(sys._MEIPASS))  # type: ignore[attr-defined]
    base_dirs.append(Path(__file__).resolve().parent)
    for base in base_dirs:
        for rel in ("icon_1024.png", "macos_app/icon_1024.png"):
            candidate = base / rel
            if candidate.exists():
                return candidate
    return None


def main():
    app = QApplication(sys.argv)
    app.setApplicationName("Lucio Ardito • BeatGrid Studio")
    icon_path = _find_icon_path()
    if icon_path is not None:
        app.setWindowIcon(QIcon(str(icon_path)))

    win = BeatGridStudioWindow()
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
