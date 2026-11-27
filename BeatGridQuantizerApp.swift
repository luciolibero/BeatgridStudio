import SwiftUI
import AppKit
import AVFoundation
import UniformTypeIdentifiers

// MARK: - Language & Localization

enum AppLanguage: String, CaseIterable, Identifiable {
    case it = "it"
    case en = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .it: return "🇮🇹 Italiano"
        case .en: return "🇬🇧 English"
        }
    }
}

struct L10n {
    let lang: AppLanguage

    func t(_ it: String, _ en: String) -> String {
        lang == .it ? it : en
    }

    // Menu Bar
    var menuFile: String { t("File", "File") }
    var menuOpenAudio: String { t("Apri File Audio…", "Open Audio File…") }
    var menuQuantize: String { t("Metti in Griglia BPM", "Quantize to BPM Grid") }
    var menuRevealWav: String { t("Mostra WAV Quantizzato nel Finder", "Reveal Quantized WAV in Finder") }
    var menuRevealCsv: String { t("Mostra Tabella CSV nel Finder", "Reveal CSV Grid in Finder") }
    var menuPlayback: String { t("Riproduzione", "Playback") }
    var menuPlayOriginal: String { t("Riproduci / Ferma Originale", "Play / Stop Original") }
    var menuPlayQuantized: String { t("Riproduci / Ferma Brano in Griglia", "Play / Stop Quantized Track") }
    var menuPlayClick: String { t("Riproduci / Ferma Versione con Click", "Play / Stop Click Track") }
    var menuStopAll: String { t("Ferma Riproduzione", "Stop Playback") }
    var menuLanguage: String { t("Lingua / Language", "Language / Lingua") }
    var menuDonate: String { t("☕ Supportami su Ko-fi…", "☕ Support me on Ko-fi…") }
    var donateBtn: String { t("☕ Offrimi un caffè su Ko-fi", "☕ Support me on Ko-fi") }

    // Header
    var subtitle: String {
        t(
            "Custom Audio Warping & Beat-Grid Quantizer • Edizione Personale Lucio Ardito",
            "Custom Audio Warping & Beat-Grid Quantizer • Lucio Ardito Personal Edition"
        )
    }

    // Drop Zone
    var dropTitle: String { t("Trascina qui un file .MP3 o .WAV", "Drag & Drop an .MP3 or .WAV file here") }
    var dropSubtitle: String {
        t(
            "oppure usa il pulsante a destra per sfogliare il tuo Mac",
            "or use the button on the right to browse your Mac"
        )
    }
    var chooseAudioFile: String { t("Scegli File Audio…", "Choose Audio File…") }
    var openPanelTitle: String { t("Scegli un file musicale MP3 o WAV", "Choose an MP3 or WAV music file") }
    var playOriginal: String { t("Ascolta Originale", "Play Original") }
    var stopOriginal: String { t("Stop Originale", "Stop Original") }

    // Waveform Editor
    var waveformHeader: String {
        t(
            "Editor Forma d'Onda & Marker Battiti (Trascina le bandierine per spostare i battiti)",
            "Waveform & Beat Marker Editor (Drag flags to move beat markers manually)"
        )
    }
    var waveformHelp: String {
        t(
            "• Trascina una bandierina ⚑ per spostare il battito • Doppio clic sull'onda per aggiungere un marker • Tasto destro (o ⌥+Clic) su una bandierina per eliminarla",
            "• Drag a flag ⚑ to move a beat • Double-click on waveform to add a marker • Right-click (or ⌥+Click) on a flag to delete it"
        )
    }
    var zoomLabel: String { t("Zoom:", "Zoom:") }
    var addMarkerCenterBtn: String { t("+ Marker", "+ Marker") }
    var deleteSelectedMarkerBtn: String { t("Elimina Marker Selezionato", "Delete Selected Marker") }
    var resetMarkersBtn: String { t("Ripristina Marker Auto", "Reset Auto Markers") }
    var analyzingWaveform: String { t("Analisi forma d'onda e transienti in corso…", "Analyzing waveform and transients…") }

    // Settings
    var settingsHeader: String { t("Parametri Beat-Grid & Warping", "Beat-Grid & Warping Parameters") }
    var autoBpmToggle: String {
        t(
            "Rileva BPM finale automaticamente (consigliato)",
            "Auto-detect target BPM (recommended)"
        )
    }
    var targetBpmLabel: String { t("BPM Target:", "Target BPM:") }
    var timeSignatureLabel: String { t("Metrica:", "Time Signature:") }
    var quantizeStrengthLabel: String { t("Forza Quantizzazione (Griglia):", "Quantize Strength (Grid):") }
    var quantizeStrengthHint: String {
        t(
            "100% = griglia matematica rigida • 70-85% = conserva groove umano",
            "100% = strict mathematical grid • 70-85% = preserves human groove"
        )
    }
    var trimStartToggle: String {
        t(
            "Taglia silenzio iniziale (parti sul 1° battito)",
            "Trim initial silence (start on 1st beat)"
        )
    }
    var generateClickToggle: String {
        t(
            "Genera anche traccia di verifica con Click Metronomo",
            "Also generate verification track with Metronome Click"
        )
    }
    var processBtnIdle: String { t("Metti in Griglia BPM", "Quantize to BPM Grid") }
    var processBtnRunning: String { t("Elaborazione…", "Processing…") }

    // Metrics
    var metricDetectedBpm: String { t("BPM Rilevato", "Detected BPM") }
    var metricTotalBeats: String { t("Battiti / Marker", "Beats / Markers") }
    var metricTempoVariation: String { t("Oscillazione Tempo Originale", "Original Tempo Variation") }

    // Output section
    var generatedFilesHeader: String { t("File Generati & Ascolto Immediato", "Generated Files & Instant Playback") }
    var playQuantized: String { t("Ascolta in Griglia", "Play Quantized") }
    var stopQuantized: String { t("Stop Brano in Griglia", "Stop Quantized") }
    var revealWavFinder: String { t("Mostra WAV nel Finder", "Show WAV in Finder") }
    var playWithClick: String { t("Ascolta con Click Metronomo", "Play with Metronome Click") }
    var stopWithClick: String { t("Stop Versione con Click", "Stop Click Version") }
    var revealClickFinder: String { t("Finder (Click)", "Finder (Click)") }

    // Table & Log
    func beatTableHeader(_ count: Int) -> String {
        t(
            "Tabella Beat-Grid & Correzioni (\(count) battiti)",
            "Beat-Grid & Corrections Table (\(count) beats)"
        )
    }
    var colBar: String { t("Battuta", "Bar") }
    var colOrigTime: String { t("T. Orig", "Orig. T") }
    var colGridTime: String { t("T. Griglia", "Grid T") }
    var colShift: String { t("Spostamento", "Shift") }
    var colLocalBpm: String { t("BPM Locale", "Local BPM") }
    var logHeader: String { t("Log di Elaborazione", "Processing Log") }

    // Status messages
    var initialStatusLog: String {
        t(
            "Trascina un file .mp3 o .wav qui sopra oppure clicca su 'Scegli File Audio…' per iniziare.",
            "Drag and drop an .mp3 or .wav file above or click 'Choose Audio File…' to begin."
        )
    }
    func fileSelectedLog(_ filename: String) -> String {
        t(
            "File selezionato: \(filename)\nAnalisi forma d'onda e marker dei battiti in corso...",
            "Selected file: \(filename)\nAnalyzing waveform and beat markers..."
        )
    }
    func unsupportedFileLog(_ filename: String) -> String {
        t(
            "Formato file non supportato: \(filename)\nUsa un file audio (.mp3, .wav, .flac, .m4a, .aiff, .ogg).",
            "Unsupported file format: \(filename)\nPlease use an audio file (.mp3, .wav, .flac, .m4a, .aiff, .ogg)."
        )
    }
    func analysisReadyLog(_ filename: String, _ count: Int, _ bpm: Double) -> String {
        t(
            "Forma d'onda pronta per \(filename): \(count) marker rilevati (~" + String(format: "%.2f", bpm) + " BPM).\nPuoi trascinare i marker a mano sull'onda oppure premere direttamente 'Metti in Griglia BPM'.",
            "Waveform ready for \(filename): \(count) markers detected (~" + String(format: "%.2f", bpm) + " BPM).\nYou can drag markers by hand on the waveform or click 'Quantize to BPM Grid' right away."
        )
    }
    func analysisErrorLog(_ filename: String, _ pythonPath: String, _ detail: String, _ missingDeps: Bool) -> String {
        let hint = missingDeps
            ? t(
                "\n\nSuggerimento: installa le dipendenze Python nella cartella dell'app:\n  python3 -m venv .venv && .venv/bin/pip install -r requirements.txt",
                "\n\nTip: install Python dependencies in the app folder:\n  python3 -m venv .venv && .venv/bin/pip install -r requirements.txt"
            )
            : ""
        return t(
            "Errore durante l'analisi di \(filename) (Python: \(pythonPath)):\n\(detail)\(hint)",
            "Error while analyzing \(filename) (Python: \(pythonPath)):\n\(detail)\(hint)"
        )
    }
    func startingProcessLog(_ filename: String) -> String {
        t(
            "Avvio warping su \(filename) usando i marker della forma d'onda...\n",
            "Starting warping on \(filename) using waveform markers...\n"
        )
    }
    func executionErrorLog(_ err: String) -> String {
        t(
            "Errore durante l'esecuzione: \(err)",
            "Execution error: \(err)"
        )
    }

    // Footer
    var footerLeft: String {
        t(
            "Realizzato su misura per Lucio Ardito",
            "Custom built for Lucio Ardito"
        )
    }
}

// MARK: - Data Models

struct BeatRow: Identifiable {
    let id = UUID()
    let index: Int
    let bar: Int
    let beatInBar: Int
    let originalTime: String
    let gridTime: String
    let correctionMs: String
    let localBpm: String
}

struct AnalysisPayload: Codable {
    let file_name: String
    let sample_rate: Int
    let channels: Int
    let duration_sec: Double
    let estimated_bpm: Double
    let bpm_min: Double
    let bpm_max: Double
    let bpm_std: Double
    let beat_times: [Double]
    let envelope: [Double]
}

struct QuantizeResultPayload: Codable {
    let output_wav: String
    let output_csv: String?
    let output_click_wav: String?
    let beats_count: Int
    let detected_bpm: Double
    let target_bpm: Double
    let bpm_min: Double
    let bpm_max: Double
    let bpm_std: Double
    let engine_used: String
}

class AudioPlayerManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying: Bool = false
    @Published var activeTrackLabel: String = ""
    @Published var currentTime: Double = 0.0
    private var player: AVAudioPlayer?
    private var timer: Timer?

    func togglePlay(url: URL, label: String) {
        if isPlaying && activeTrackLabel == label {
            stop()
            return
        }
        stop()
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            player?.play()
            isPlaying = true
            activeTrackLabel = label
            timer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { [weak self] _ in
                guard let self = self, let p = self.player, p.isPlaying else { return }
                self.currentTime = p.currentTime
            }
        } catch {
            print("Audio playback error: \(error)")
        }
    }

    func seek(to timeSec: Double) {
        if let p = player {
            p.currentTime = max(0.0, min(timeSec, p.duration))
            currentTime = p.currentTime
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        player?.stop()
        player = nil
        isPlaying = false
        activeTrackLabel = ""
        currentTime = 0.0
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async {
            self.stop()
        }
    }
}

// MARK: - Main ViewModel

class BeatGridViewModel: ObservableObject {
    static let supportedAudioExtensions: Set<String> = ["mp3", "wav", "flac", "m4a", "aiff", "aif", "ogg"]
    static let minMarkerSpacingSec: Double = 0.04

    @Published var language: AppLanguage = {
        if let saved = UserDefaults.standard.string(forKey: "app_language"),
           let lang = AppLanguage(rawValue: saved) {
            return lang
        }
        return .it
    }() {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "app_language")
            if inputFileURL == nil && !isProcessing {
                statusLog = l10n.initialStatusLog
            }
        }
    }

    var l10n: L10n { L10n(lang: language) }

    @Published var inputFileURL: URL? = nil
    @Published var autoDetectBPM: Bool = true
    @Published var customBPM: Double = 120.0
    @Published var hintBPM: Double = 120.0
    @Published var strength: Double = 1.0
    @Published var trimStart: Bool = false
    @Published var generateClickTrack: Bool = true
    @Published var beatsPerBar: Int = 4

    @Published var isAnalyzing: Bool = false
    @Published var isProcessing: Bool = false
    @Published var statusLog: String = ""
    @Published var detectedBPMText: String = "—"
    @Published var detectedBeatsCount: String = "—"
    @Published var bpmVariationText: String = "—"

    // Waveform & Draggable Beat Markers
    @Published var waveformEnvelope: [Double] = []
    @Published var audioDuration: Double = 0.0
    @Published var beatMarkers: [Double] = []
    @Published var originalAutoMarkers: [Double] = []
    @Published var selectedMarkerIndex: Int? = nil
    @Published var waveformZoom: Double = 1.0

    @Published var outputWavURL: URL? = nil
    @Published var outputClickWavURL: URL? = nil
    @Published var outputCsvURL: URL? = nil
    @Published var beatRows: [BeatRow] = []
    @Published var isDropTargeted: Bool = false

    private var analysisGeneration: Int = 0
    private var activeAnalysisProcess: Process? = nil

    let projectDir: String = {
        let fm = FileManager.default
        let execURL = Bundle.main.executableURL ?? URL(fileURLWithPath: CommandLine.arguments[0])
        let bundleParent = execURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        if fm.fileExists(atPath: bundleParent.appendingPathComponent("beat_grid_quantizer.py").path)
            || fm.fileExists(atPath: bundleParent.appendingPathComponent(".venv").path) {
            return bundleParent.path
        }
        return fm.currentDirectoryPath
    }()

    var scriptPath: String {
        let fm = FileManager.default
        let externalScript = "\(projectDir)/beat_grid_quantizer.py"
        if fm.fileExists(atPath: externalScript) {
            return externalScript
        }
        if let bundledScript = Bundle.main.resourceURL?.appendingPathComponent("beat_grid_quantizer.py").path,
           fm.fileExists(atPath: bundledScript) {
            return bundledScript
        }
        return "\(fm.currentDirectoryPath)/beat_grid_quantizer.py"
    }

    var pythonBin: String {
        let fm = FileManager.default
        var candidates: [String] = []
        if let envPy = ProcessInfo.processInfo.environment["BEATGRID_PYTHON"], !envPy.isEmpty {
            candidates.append(envPy)
        }
        candidates.append(contentsOf: [
            "\(projectDir)/.venv/bin/python3.12",
            "\(projectDir)/.venv/bin/python3",
        ])
        if let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let supportVenv = appSupport.appendingPathComponent("BeatGridStudio/.venv/bin").path
            candidates.append("\(supportVenv)/python3.12")
            candidates.append("\(supportVenv)/python3")
        }
        let cwd = fm.currentDirectoryPath
        candidates.append(contentsOf: [
            "\(cwd)/.venv/bin/python3.12",
            "\(cwd)/.venv/bin/python3",
            "/opt/homebrew/bin/python3.12",
            "/opt/homebrew/bin/python3.11",
            "/opt/homebrew/bin/python3",
            "/usr/local/bin/python3.12",
            "/usr/local/bin/python3",
            "/usr/bin/python3"
        ])
        for path in candidates where fm.isExecutableFile(atPath: path) {
            return path
        }
        return "/usr/bin/python3"
    }

    init() {
        self.statusLog = L10n(lang: self.language).initialStatusLog
    }

    func selectFile(player: AudioPlayerManager) {
        let panel = NSOpenPanel()
        panel.title = l10n.openPanelTitle
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio, .mp3, .wav, .aiff]
        if panel.runModal() == .OK, let url = panel.url {
            setInputFile(url, player: player)
        }
    }

    func handleDroppedURL(_ url: URL, player: AudioPlayerManager) {
        var isDir: ObjCBool = false
        guard url.isFileURL,
              FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir),
              !isDir.boolValue,
              Self.supportedAudioExtensions.contains(url.pathExtension.lowercased()) else {
            statusLog = l10n.unsupportedFileLog(url.lastPathComponent)
            return
        }
        setInputFile(url, player: player)
    }

    func setInputFile(_ url: URL, player: AudioPlayerManager) {
        player.stop()
        activeAnalysisProcess?.terminate()
        activeAnalysisProcess = nil
        analysisGeneration += 1
        let currentGen = analysisGeneration

        inputFileURL = url
        outputWavURL = nil
        outputClickWavURL = nil
        outputCsvURL = nil
        beatRows = []
        waveformEnvelope = []
        beatMarkers = []
        originalAutoMarkers = []
        selectedMarkerIndex = nil
        audioDuration = 0.0
        detectedBPMText = "—"
        detectedBeatsCount = "—"
        bpmVariationText = "—"
        statusLog = l10n.fileSelectedLog(url.lastPathComponent)
        analyzeWaveformAndBeats(url: url, generation: currentGen)
    }

    func analyzeWaveformAndBeats(url: URL, generation: Int) {
        isAnalyzing = true
        let tempJsonURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("beatgrid_analysis_\(UUID().uuidString).json")

        let pyExec = self.pythonBin
        let args = [
            scriptPath,
            url.path,
            "--analyze-json",
            tempJsonURL.path,
            "--hint-bpm",
            String(format: "%.1f", max(40.0, min(hintBPM, 240.0)))
        ]

        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: pyExec)
            process.arguments = args

            var env = ProcessInfo.processInfo.environment
            env["PATH"] = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:" + (env["PATH"] ?? "")
            process.environment = env

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe

            DispatchQueue.main.async {
                if self.analysisGeneration == generation {
                    self.activeAnalysisProcess = process
                }
            }

            do {
                try process.run()
                let outputData = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                let outputText = String(data: outputData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

                let jsonData = try? Data(contentsOf: tempJsonURL)
                try? FileManager.default.removeItem(at: tempJsonURL)

                if process.terminationStatus == 0,
                   let data = jsonData,
                   let payload = try? JSONDecoder().decode(AnalysisPayload.self, from: data) {
                    DispatchQueue.main.async {
                        guard self.analysisGeneration == generation else { return }
                        self.activeAnalysisProcess = nil
                        self.isAnalyzing = false
                        self.waveformEnvelope = payload.envelope
                        self.audioDuration = payload.duration_sec
                        self.beatMarkers = payload.beat_times
                        self.originalAutoMarkers = payload.beat_times
                        if payload.estimated_bpm >= 40.0 && payload.estimated_bpm <= 240.0 {
                            self.customBPM = round(payload.estimated_bpm)
                        }
                        self.recalculateLiveMetrics()
                        self.statusLog = self.l10n.analysisReadyLog(
                            url.lastPathComponent,
                            payload.beat_times.count,
                            payload.estimated_bpm
                        )
                    }
                } else {
                    let missingDeps = outputText.contains("ModuleNotFoundError") || outputText.contains("No module named")
                    let detail = outputText.isEmpty ? "Exit code \(process.terminationStatus)" : outputText
                    DispatchQueue.main.async {
                        guard self.analysisGeneration == generation else { return }
                        self.activeAnalysisProcess = nil
                        self.isAnalyzing = false
                        self.statusLog = self.l10n.analysisErrorLog(
                            url.lastPathComponent,
                            pyExec,
                            detail,
                            missingDeps
                        )
                    }
                }
            } catch {
                try? FileManager.default.removeItem(at: tempJsonURL)
                DispatchQueue.main.async {
                    guard self.analysisGeneration == generation else { return }
                    self.activeAnalysisProcess = nil
                    self.isAnalyzing = false
                    self.statusLog = self.l10n.analysisErrorLog(
                        url.lastPathComponent,
                        pyExec,
                        error.localizedDescription,
                        false
                    )
                }
            }
        }
    }

    // MARK: - Manual Marker Editing

    func updateMarker(at index: Int, to newTime: Double) {
        guard index >= 0 && index < beatMarkers.count else { return }
        let spacing = Self.minMarkerSpacingSec
        let minT = index > 0 ? beatMarkers[index - 1] + spacing : 0.0
        let maxT = index < beatMarkers.count - 1 ? beatMarkers[index + 1] - spacing : max(0.01, audioDuration - 0.01)
        let clamped = max(minT, min(newTime, maxT))
        beatMarkers[index] = clamped
        selectedMarkerIndex = index
        recalculateLiveMetrics()
    }

    func addMarker(near timeSec: Double) {
        guard audioDuration > 0 else { return }
        let spacing = Self.minMarkerSpacingSec
        let offsets: [Double] = [0.0, 0.1, -0.1, 0.2, -0.2, 0.35, -0.35]
        var chosen: Double? = nil
        for off in offsets {
            let candidate = max(0.01, min(timeSec + off, audioDuration - 0.01))
            if !beatMarkers.contains(where: { abs($0 - candidate) < spacing }) {
                chosen = candidate
                break
            }
        }
        guard let finalTime = chosen else { return }
        beatMarkers.append(finalTime)
        beatMarkers.sort()
        selectedMarkerIndex = beatMarkers.firstIndex(of: finalTime)
        recalculateLiveMetrics()
    }

    func deleteMarker(at index: Int) {
        guard beatMarkers.count > 2, index >= 0 && index < beatMarkers.count else { return }
        beatMarkers.remove(at: index)
        selectedMarkerIndex = nil
        recalculateLiveMetrics()
    }

    func deleteSelectedMarker() {
        if let idx = selectedMarkerIndex {
            deleteMarker(at: idx)
        }
    }

    func resetToAutoMarkers() {
        guard !originalAutoMarkers.isEmpty else { return }
        beatMarkers = originalAutoMarkers
        selectedMarkerIndex = nil
        recalculateLiveMetrics()
    }

    func recalculateLiveMetrics() {
        detectedBeatsCount = "\(beatMarkers.count)"
        guard beatMarkers.count >= 2 else { return }
        var ibis: [Double] = []
        for i in 0..<(beatMarkers.count - 1) {
            let dt = beatMarkers[i + 1] - beatMarkers[i]
            if dt >= Self.minMarkerSpacingSec { ibis.append(dt) }
        }
        guard !ibis.isEmpty else { return }
        let sortedIbis = ibis.sorted()
        let mid = sortedIbis.count / 2
        let medianIbi: Double = (sortedIbis.count % 2 == 0)
            ? (sortedIbis[mid - 1] + sortedIbis[mid]) / 2.0
            : sortedIbis[mid]
        let medianBpm = 60.0 / medianIbi
        let bpms = ibis.map { 60.0 / $0 }
        let minBpm = bpms.min() ?? medianBpm
        let maxBpm = bpms.max() ?? medianBpm
        let meanBpm = bpms.reduce(0.0, +) / Double(bpms.count)
        let variance = bpms.map { ($0 - meanBpm) * ($0 - meanBpm) }.reduce(0.0, +) / Double(bpms.count)
        let stdBpm = sqrt(variance)

        detectedBPMText = String(format: "%.2f BPM", medianBpm)
        bpmVariationText = String(format: "min %.1f, max %.1f, std ±%.2f BPM", minBpm, maxBpm, stdBpm)
    }

    // MARK: - Quantization Execution

    func runQuantization(player: AudioPlayerManager) {
        guard let inputURL = inputFileURL else { return }
        player.stop()
        customBPM = max(40.0, min(customBPM, 240.0))

        isProcessing = true
        statusLog = l10n.startingProcessLog(inputURL.lastPathComponent)
        outputWavURL = nil
        outputClickWavURL = nil
        outputCsvURL = nil
        beatRows = []

        let tempBeatsURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("custom_beats_\(UUID().uuidString).json")
        let tempResultURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("quantize_result_\(UUID().uuidString).json")

        if beatMarkers.count >= 2,
           let data = try? JSONSerialization.data(withJSONObject: ["beat_times": beatMarkers]) {
            try? data.write(to: tempBeatsURL)
        }

        let pyExec = self.pythonBin
        var args: [String] = [scriptPath, inputURL.path, "--result-json", tempResultURL.path]
        if FileManager.default.fileExists(atPath: tempBeatsURL.path) {
            args.append(contentsOf: ["--beats-file", tempBeatsURL.path])
        }
        if !autoDetectBPM {
            args.append(contentsOf: ["--bpm", String(format: "%.2f", customBPM)])
        }
        args.append(contentsOf: ["--hint-bpm", String(format: "%.1f", max(40.0, min(hintBPM, 240.0)))])
        args.append(contentsOf: ["--strength", String(format: "%.2f", strength)])
        args.append(contentsOf: ["--beats-per-bar", "\(max(1, beatsPerBar))"])
        if trimStart {
            args.append("--trim-start")
        }
        if generateClickTrack {
            args.append("--click")
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: pyExec)
            process.arguments = args

            var env = ProcessInfo.processInfo.environment
            let extraPaths = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
            env["PATH"] = extraPaths + ":" + (env["PATH"] ?? "")
            process.environment = env

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe

            do {
                try process.run()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                try? FileManager.default.removeItem(at: tempBeatsURL)

                let output = String(data: data, encoding: .utf8) ?? ""
                let resultData = try? Data(contentsOf: tempResultURL)
                try? FileManager.default.removeItem(at: tempResultURL)

                let decodedResult = resultData.flatMap { try? JSONDecoder().decode(QuantizeResultPayload.self, from: $0) }
                let status = process.terminationStatus

                DispatchQueue.main.async {
                    self.isProcessing = false
                    if status != 0 {
                        self.statusLog = output.isEmpty
                            ? self.l10n.executionErrorLog("Exit code \(status)")
                            : output
                        return
                    }
                    self.statusLog = output
                    if let res = decodedResult {
                        self.applyQuantizeResult(res)
                    } else {
                        self.parseScriptOutput(output)
                    }
                }
            } catch {
                try? FileManager.default.removeItem(at: tempBeatsURL)
                try? FileManager.default.removeItem(at: tempResultURL)
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.statusLog = self.l10n.executionErrorLog(error.localizedDescription)
                }
            }
        }
    }

    private func applyQuantizeResult(_ res: QuantizeResultPayload) {
        let fm = FileManager.default
        detectedBeatsCount = "\(res.beats_count)"
        detectedBPMText = String(format: "%.2f BPM", res.detected_bpm)
        bpmVariationText = String(
            format: "min %.1f, max %.1f, std ±%.2f BPM",
            res.bpm_min, res.bpm_max, res.bpm_std
        )
        let wavURL = URL(fileURLWithPath: res.output_wav)
        if fm.fileExists(atPath: wavURL.path) {
            outputWavURL = wavURL
        }
        if let csvPath = res.output_csv {
            let csvURL = URL(fileURLWithPath: csvPath)
            if fm.fileExists(atPath: csvURL.path) {
                outputCsvURL = csvURL
                loadCsvRows(from: csvURL)
            }
        }
        if let clickPath = res.output_click_wav {
            let clickURL = URL(fileURLWithPath: clickPath)
            if fm.fileExists(atPath: clickURL.path) {
                outputClickWavURL = clickURL
            }
        }
    }

    private func parseScriptOutput(_ text: String) {
        for line in text.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("Battiti rilevati:") {
                detectedBeatsCount = trimmed.replacingOccurrences(of: "Battiti rilevati:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("BPM medio rilevato:") {
                if let parenRange = trimmed.range(of: "(") {
                    let mainPart = trimmed[..<parenRange.lowerBound]
                        .replacingOccurrences(of: "BPM medio rilevato:", with: "")
                        .trimmingCharacters(in: .whitespaces)
                    detectedBPMText = mainPart
                    let varPart = trimmed[parenRange.lowerBound...]
                        .trimmingCharacters(in: CharacterSet(charactersIn: "()"))
                        .replacingOccurrences(of: "oscillazione: ", with: "")
                    bpmVariationText = varPart
                } else {
                    detectedBPMText = trimmed.replacingOccurrences(of: "BPM medio rilevato:", with: "").trimmingCharacters(in: .whitespaces)
                }
            } else if trimmed.hasPrefix("4. Salvataggio file audio quantizzato:") {
                let path = trimmed.replacingOccurrences(of: "4. Salvataggio file audio quantizzato:", with: "").trimmingCharacters(in: .whitespaces)
                let url = URL(fileURLWithPath: path)
                if FileManager.default.fileExists(atPath: url.path) {
                    outputWavURL = url
                }
            } else if trimmed.hasPrefix("Tabella Beat-Grid esportata in:") {
                let path = trimmed.replacingOccurrences(of: "Tabella Beat-Grid esportata in:", with: "").trimmingCharacters(in: .whitespaces)
                let url = URL(fileURLWithPath: path)
                if FileManager.default.fileExists(atPath: url.path) {
                    outputCsvURL = url
                    loadCsvRows(from: url)
                }
            } else if trimmed.hasPrefix("File di verifica con Click Metronomo salvato in:") {
                let path = trimmed.replacingOccurrences(of: "File di verifica con Click Metronomo salvato in:", with: "").trimmingCharacters(in: .whitespaces)
                let url = URL(fileURLWithPath: path)
                if FileManager.default.fileExists(atPath: url.path) {
                    outputClickWavURL = url
                }
            }
        }
    }

    private func loadCsvRows(from url: URL) {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return }
        let lines = content.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard lines.count > 1 else { return }
        var parsed: [BeatRow] = []
        for line in lines.dropFirst() {
            let cols = line.components(separatedBy: ",")
            if cols.count >= 7,
               let idx = Int(cols[0]),
               let bar = Int(cols[1]),
               let beat = Int(cols[2]) {
                parsed.append(
                    BeatRow(
                        index: idx,
                        bar: bar,
                        beatInBar: beat,
                        originalTime: cols[3] + " s",
                        gridTime: cols[4] + " s",
                        correctionMs: cols[5] + " ms",
                        localBpm: cols[6]
                    )
                )
            }
        }
        beatRows = parsed
    }

    func revealInFinder(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func openKofiDonation() {
        if let url = URL(string: "https://ko-fi.com/lucio54341") {
            NSWorkspace.shared.open(url)
        }
    }
}

// MARK: - Isolated Playhead Overlay (avoids re-rendering full waveform at 25Hz)

struct PlayheadOverlayView: View {
    @ObservedObject var player: AudioPlayerManager
    let audioDuration: Double
    let contentWidth: CGFloat
    let height: CGFloat

    var body: some View {
        if player.isPlaying && player.activeTrackLabel == "orig" && audioDuration > 0 {
            let playX = CGFloat(player.currentTime / audioDuration) * contentWidth
            Rectangle()
                .fill(Color.green)
                .frame(width: 2, height: height)
                .offset(x: playX)
                .allowsHitTesting(false)
        }
    }
}

// MARK: - Interactive Waveform & Draggable Beat Markers View

struct WaveformMarkerEditorView: View {
    @ObservedObject var vm: BeatGridViewModel
    let player: AudioPlayerManager

    var body: some View {
        let t = vm.l10n
        GroupBox(label: Label(t.waveformHeader, systemImage: "waveform.and.magnifyingglass")) {
            VStack(alignment: .leading, spacing: 8) {
                // Toolbar: Zoom + Add / Delete / Reset Marker
                HStack(spacing: 12) {
                    Text(t.zoomLabel)
                        .font(.caption.bold())
                    Slider(value: $vm.waveformZoom, in: 1.0...12.0, step: 0.5)
                        .frame(width: 140)
                    Text(String(format: "%.1fx", vm.waveformZoom))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.orange)

                    Divider().frame(height: 18)

                    Button {
                        let targetT = (player.isPlaying && player.activeTrackLabel == "orig")
                            ? player.currentTime
                            : (vm.audioDuration * 0.5)
                        vm.addMarker(near: targetT)
                    } label: {
                        Label(t.addMarkerCenterBtn, systemImage: "plus.circle.fill")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.audioDuration <= 0)

                    Button {
                        vm.deleteSelectedMarker()
                    } label: {
                        Label(t.deleteSelectedMarkerBtn, systemImage: "trash")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.selectedMarkerIndex == nil || vm.beatMarkers.count <= 2)

                    Button {
                        vm.resetToAutoMarkers()
                    } label: {
                        Label(t.resetMarkersBtn, systemImage: "arrow.counterclockwise")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.originalAutoMarkers.isEmpty)

                    Spacer()

                    Text(t.waveformHelp)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                // Waveform Canvas inside Horizontal ScrollView
                GeometryReader { outerGeo in
                    let baseWidth = max(600.0, outerGeo.size.width)
                    let contentWidth = baseWidth * vm.waveformZoom
                    let height = outerGeo.size.height

                    ScrollView(.horizontal, showsIndicators: true) {
                        ZStack(alignment: .topLeading) {
                            // 1. Background + Waveform Envelope Canvas
                            Canvas { context, size in
                                let midY = size.height / 2.0
                                // Center horizontal axis
                                var centerLine = Path()
                                centerLine.move(to: CGPoint(x: 0, y: midY))
                                centerLine.addLine(to: CGPoint(x: size.width, y: midY))
                                context.stroke(centerLine, with: .color(Color.white.opacity(0.12)), lineWidth: 1)

                                // Second ticks along bottom
                                if vm.audioDuration > 0 {
                                    let stepSec: Double = vm.audioDuration > 60 ? 5.0 : 1.0
                                    var curSec = 0.0
                                    while curSec <= vm.audioDuration {
                                        let x = CGFloat(curSec / vm.audioDuration) * size.width
                                        var tick = Path()
                                        tick.move(to: CGPoint(x: x, y: size.height - 14))
                                        tick.addLine(to: CGPoint(x: x, y: size.height))
                                        context.stroke(tick, with: .color(Color.secondary.opacity(0.4)), lineWidth: 1)
                                        let txt = Text(String(format: "%.0fs", curSec))
                                            .font(.system(size: 9, design: .monospaced))
                                            .foregroundColor(.secondary)
                                        context.draw(txt, at: CGPoint(x: x + 14, y: size.height - 8))
                                        curSec += stepSec
                                    }
                                }

                                // Waveform bars
                                let env = vm.waveformEnvelope
                                guard !env.isEmpty else { return }
                                let stepX = size.width / CGFloat(env.count)
                                let maxAmpHeight = (size.height - 34.0) * 0.48

                                var wavePath = Path()
                                for (i, amp) in env.enumerated() {
                                    let x = CGFloat(i) * stepX
                                    let h = max(1.5, CGFloat(amp) * maxAmpHeight)
                                    wavePath.move(to: CGPoint(x: x, y: midY - h))
                                    wavePath.addLine(to: CGPoint(x: x, y: midY + h))
                                }
                                context.stroke(
                                    wavePath,
                                    with: .color(Color.cyan.opacity(0.78)),
                                    lineWidth: max(1.0, stepX * 0.75)
                                )
                            }
                            .frame(width: contentWidth, height: height)
                            .background(Color(red: 0.07, green: 0.08, blue: 0.11))
                            .contentShape(Rectangle())
                            .gesture(
                                SpatialTapGesture(count: 2)
                                    .onEnded { value in
                                        guard vm.audioDuration > 0 else { return }
                                        let ratio = Double(max(0, min(value.location.x, contentWidth)) / contentWidth)
                                        vm.addMarker(near: ratio * vm.audioDuration)
                                    }
                            )
                            .simultaneousGesture(
                                SpatialTapGesture(count: 1)
                                    .onEnded { value in
                                        guard vm.audioDuration > 0,
                                              player.isPlaying,
                                              player.activeTrackLabel == "orig" else { return }
                                        let ratio = Double(max(0, min(value.location.x, contentWidth)) / contentWidth)
                                        player.seek(to: ratio * vm.audioDuration)
                                    }
                            )

                            // 2. Isolated Playhead line when playing original
                            PlayheadOverlayView(
                                player: player,
                                audioDuration: vm.audioDuration,
                                contentWidth: contentWidth,
                                height: height
                            )

                            // 3. Draggable Beat Markers (Ableton-style yellow/orange warp flags)
                            if vm.audioDuration > 0 {
                                ForEach(Array(vm.beatMarkers.enumerated()), id: \.offset) { idx, beatTime in
                                    let isDownbeat = (idx % vm.beatsPerBar) == 0
                                    let isSelected = (vm.selectedMarkerIndex == idx)
                                    let barNum = (idx / vm.beatsPerBar) + 1
                                    let beatInBar = (idx % vm.beatsPerBar) + 1
                                    let xPos = CGFloat(beatTime / vm.audioDuration) * contentWidth
                                    let markerColor: Color = isSelected ? Color.yellow : (isDownbeat ? Color.orange : Color(red: 1.0, green: 0.75, blue: 0.25))

                                    ZStack(alignment: .top) {
                                        Rectangle()
                                            .fill(markerColor.opacity(isDownbeat || isSelected ? 0.95 : 0.7))
                                            .frame(width: isDownbeat || isSelected ? 2.2 : 1.3, height: height)

                                        Text("\(barNum).\(beatInBar)")
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 2)
                                            .background(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(markerColor)
                                            )
                                            .foregroundStyle(Color.black)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .stroke(isSelected ? Color.white : Color.clear, lineWidth: 1.5)
                                            )
                                    }
                                    .frame(width: 36, height: height)
                                    .contentShape(Rectangle())
                                    .position(x: xPos, y: height / 2.0)
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { drag in
                                                if abs(drag.translation.width) >= 2.0 {
                                                    let newX = max(0.0, min(drag.location.x, contentWidth))
                                                    let newTime = Double(newX / contentWidth) * vm.audioDuration
                                                    vm.updateMarker(at: idx, to: newTime)
                                                }
                                            }
                                            .onEnded { drag in
                                                if abs(drag.translation.width) < 3.0 && abs(drag.translation.height) < 3.0 {
                                                    if NSEvent.modifierFlags.contains(.option) {
                                                        vm.deleteMarker(at: idx)
                                                    } else {
                                                        vm.selectedMarkerIndex = idx
                                                    }
                                                }
                                            }
                                    )
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            vm.deleteMarker(at: idx)
                                        } label: {
                                            Label(t.deleteSelectedMarkerBtn, systemImage: "trash")
                                        }
                                    }
                                }
                            }

                            if vm.isAnalyzing {
                                HStack(spacing: 10) {
                                    ProgressView().controlSize(.small)
                                    Text(t.analyzingWaveform)
                                        .font(.caption.bold())
                                        .foregroundStyle(.orange)
                                }
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.75)))
                                .position(x: baseWidth / 2, y: height / 2)
                            }
                        }
                        .frame(width: contentWidth, height: height)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                    )
                }
                .frame(height: 150)
            }
            .padding(6)
        }
    }
}

// MARK: - Main Content View

struct ContentView: View {
    @ObservedObject var vm: BeatGridViewModel
    @ObservedObject var player: AudioPlayerManager

    var body: some View {
        let t = vm.l10n

        VStack(spacing: 12) {
            // Header + Language Switcher
            HStack(spacing: 14) {
                Image(systemName: "metronome.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Color.orange)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text("Lucio Ardito")
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(Color.orange)
                        Text("•")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                        Text("BeatGrid Studio")
                            .font(.title2.bold())
                    }
                    Text(t.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()

                HStack(spacing: 6) {
                    Image(systemName: "globe")
                        .foregroundStyle(.secondary)
                    Picker("", selection: $vm.language) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 190)
                }

                Text("LA Custom Audio Engine")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.orange.opacity(0.15)))
                    .foregroundStyle(Color.orange)
            }

            // Drop Zone + File Selector
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        vm.isDropTargeted ? Color.orange : Color.secondary.opacity(0.35),
                        style: StrokeStyle(lineWidth: vm.isDropTargeted ? 2.5 : 1.5, dash: [6])
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(vm.isDropTargeted ? Color.orange.opacity(0.1) : Color(NSColor.controlBackgroundColor))
                    )

                HStack(spacing: 16) {
                    Image(systemName: vm.inputFileURL == nil ? "waveform.badge.plus" : "music.note.list")
                        .font(.system(size: 28))
                        .foregroundStyle(vm.inputFileURL == nil ? Color.secondary : Color.orange)

                    VStack(alignment: .leading, spacing: 2) {
                        if let url = vm.inputFileURL {
                            Text(url.lastPathComponent)
                                .font(.headline)
                                .lineLimit(1)
                            Text(url.deletingLastPathComponent().path)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        } else {
                            Text(t.dropTitle)
                                .font(.headline)
                            Text(t.dropSubtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    if let inputURL = vm.inputFileURL {
                        Button {
                            player.togglePlay(url: inputURL, label: "orig")
                        } label: {
                            Label(
                                player.isPlaying && player.activeTrackLabel == "orig" ? t.stopOriginal : t.playOriginal,
                                systemImage: player.isPlaying && player.activeTrackLabel == "orig" ? "stop.fill" : "play.fill"
                            )
                        }
                        .buttonStyle(.bordered)
                    }

                    Button(t.chooseAudioFile) {
                        vm.selectFile(player: player)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .frame(height: 68)
            .onDrop(of: [.fileURL], isTargeted: $vm.isDropTargeted) { providers in
                guard let provider = providers.first else { return false }
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    if let url = url {
                        DispatchQueue.main.async {
                            vm.handleDroppedURL(url, player: player)
                        }
                    }
                }
                return true
            }

            // Interactive Waveform & Draggable Beat Markers Editor
            WaveformMarkerEditorView(vm: vm, player: player)

            // Settings Panel
            GroupBox(label: Label(t.settingsHeader, systemImage: "slider.horizontal.3")) {
                VStack(spacing: 10) {
                    HStack(spacing: 24) {
                        Toggle(t.autoBpmToggle, isOn: $vm.autoDetectBPM)
                            .toggleStyle(.checkbox)

                        if !vm.autoDetectBPM {
                            HStack(spacing: 8) {
                                Text(t.targetBpmLabel)
                                    .fontWeight(.medium)
                                TextField("BPM", value: $vm.customBPM, format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 75)
                                    .onSubmit {
                                        vm.customBPM = max(40.0, min(vm.customBPM, 240.0))
                                    }
                                Stepper("", value: $vm.customBPM, in: 40...240, step: 1)
                                    .labelsHidden()
                            }
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Text(t.timeSignatureLabel)
                            Picker("", selection: $vm.beatsPerBar) {
                                Text("4/4").tag(4)
                                Text("3/4").tag(3)
                                Text("6/8 (2)").tag(2)
                            }
                            .frame(width: 90)
                        }
                    }

                    Divider()

                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(t.quantizeStrengthLabel)
                                Text("\(Int(round(vm.strength * 100)))%")
                                    .fontWeight(.bold)
                                    .foregroundStyle(.orange)
                            }
                            Slider(value: $vm.strength, in: 0.1...1.0, step: 0.05)
                                .frame(width: 240)
                            Text(t.quantizeStrengthHint)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Divider().frame(height: 44)

                        VStack(alignment: .leading, spacing: 6) {
                            Toggle(t.trimStartToggle, isOn: $vm.trimStart)
                            Toggle(t.generateClickToggle, isOn: $vm.generateClickTrack)
                        }

                        Spacer()

                        Button {
                            vm.runQuantization(player: player)
                        } label: {
                            HStack(spacing: 8) {
                                if vm.isProcessing {
                                    ProgressView()
                                        .controlSize(.small)
                                } else {
                                    Image(systemName: "wand.and.stars")
                                }
                                Text(vm.isProcessing ? t.processBtnRunning : t.processBtnIdle)
                                    .fontWeight(.semibold)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                        .disabled(vm.inputFileURL == nil || vm.isProcessing || vm.isAnalyzing)
                    }
                }
                .padding(6)
            }

            // Results & Metrics Bar
            HStack(spacing: 12) {
                MetricCard(title: t.metricDetectedBpm, value: vm.detectedBPMText, icon: "speedometer")
                MetricCard(title: t.metricTotalBeats, value: vm.detectedBeatsCount, icon: "waveform.path.ecg")
                MetricCard(title: t.metricTempoVariation, value: vm.bpmVariationText, icon: "chart.xyaxis.line")
            }

            // Output Player & Finder Actions
            if vm.outputWavURL != nil {
                GroupBox(label: Label(t.generatedFilesHeader, systemImage: "checkmark.seal.fill")) {
                    HStack(spacing: 12) {
                        if let outWav = vm.outputWavURL {
                            Button {
                                player.togglePlay(url: outWav, label: "warped")
                            } label: {
                                Label(
                                    player.isPlaying && player.activeTrackLabel == "warped" ? t.stopQuantized : t.playQuantized,
                                    systemImage: player.isPlaying && player.activeTrackLabel == "warped" ? "stop.circle.fill" : "play.circle.fill"
                                )
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)

                            Button {
                                vm.revealInFinder(outWav)
                            } label: {
                                Label(t.revealWavFinder, systemImage: "folder")
                            }
                        }

                        if let clickWav = vm.outputClickWavURL {
                            Button {
                                player.togglePlay(url: clickWav, label: "click")
                            } label: {
                                Label(
                                    player.isPlaying && player.activeTrackLabel == "click" ? t.stopWithClick : t.playWithClick,
                                    systemImage: player.isPlaying && player.activeTrackLabel == "click" ? "stop.circle.fill" : "metronome"
                                )
                            }
                            .buttonStyle(.bordered)

                            Button {
                                vm.revealInFinder(clickWav)
                            } label: {
                                Label(t.revealClickFinder, systemImage: "folder")
                            }
                        }

                        Spacer()
                    }
                    .padding(4)
                }
            }

            // Bottom Split: Beat Grid Table + Console Log
            HSplitView {
                VStack(alignment: .leading, spacing: 6) {
                    Text(t.beatTableHeader(vm.beatRows.count))
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)

                    Table(vm.beatRows) {
                        TableColumn("#") { row in Text("\(row.index)").monospacedDigit() }.width(35)
                        TableColumn(t.colBar) { row in Text("\(row.bar).\(row.beatInBar)").monospacedDigit().fontWeight(row.beatInBar == 1 ? .bold : .regular) }.width(60)
                        TableColumn(t.colOrigTime) { row in Text(row.originalTime).monospacedDigit() }.width(75)
                        TableColumn(t.colGridTime) { row in Text(row.gridTime).monospacedDigit() }.width(75)
                        TableColumn(t.colShift) { row in
                            Text(row.correctionMs)
                                .monospacedDigit()
                                .foregroundStyle(row.correctionMs.hasPrefix("-") ? Color.blue : Color.orange)
                        }.width(90)
                        TableColumn(t.colLocalBpm) { row in Text(row.localBpm).monospacedDigit() }.width(80)
                    }
                }
                .frame(minWidth: 440)

                VStack(alignment: .leading, spacing: 6) {
                    Text(t.logHeader)
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)

                    ScrollView {
                        Text(vm.statusLog)
                            .font(.system(.caption, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(8)
                    }
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.textBackgroundColor)))
                }
                .frame(minWidth: 260)
            }
            .frame(minHeight: 155)

            // Footer signature + Donate Button
            HStack {
                Text(t.footerLeft)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    vm.openKofiDonation()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.pink)
                        Text(t.donateBtn)
                            .fontWeight(.semibold)
                    }
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                }
                .buttonStyle(.bordered)
                .tint(.orange)
                Spacer()
                Text("BeatGrid Studio v1.3 • Interactive Waveform Edition • macOS Native")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(minWidth: 940, minHeight: 780)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.orange)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.system(.callout, design: .rounded).bold())
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(NSColor.controlBackgroundColor)))
    }
}

// MARK: - App Entry Point & Menu Bar

@main
struct BeatGridQuantizerApp: App {
    @StateObject private var vm = BeatGridViewModel()
    @StateObject private var player = AudioPlayerManager()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        let t = vm.l10n

        WindowGroup("Lucio Ardito • BeatGrid Studio") {
            ContentView(vm: vm, player: player)
        }
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button(t.menuOpenAudio) {
                    vm.selectFile(player: player)
                }
                .keyboardShortcut("o", modifiers: [.command])

                Button(t.menuQuantize) {
                    vm.runQuantization(player: player)
                }
                .keyboardShortcut("r", modifiers: [.command])
                .disabled(vm.inputFileURL == nil || vm.isProcessing || vm.isAnalyzing)

                Divider()

                Button(t.menuRevealWav) {
                    if let url = vm.outputWavURL {
                        vm.revealInFinder(url)
                    }
                }
                .keyboardShortcut("f", modifiers: [.command, .shift])
                .disabled(vm.outputWavURL == nil)

                Button(t.menuRevealCsv) {
                    if let url = vm.outputCsvURL {
                        vm.revealInFinder(url)
                    }
                }
                .disabled(vm.outputCsvURL == nil)
            }

            CommandMenu(t.menuPlayback) {
                Button(t.menuPlayOriginal) {
                    if let url = vm.inputFileURL {
                        player.togglePlay(url: url, label: "orig")
                    }
                }
                .keyboardShortcut("1", modifiers: [.command])
                .disabled(vm.inputFileURL == nil)

                Button(t.menuPlayQuantized) {
                    if let url = vm.outputWavURL {
                        player.togglePlay(url: url, label: "warped")
                    }
                }
                .keyboardShortcut("2", modifiers: [.command])
                .disabled(vm.outputWavURL == nil)

                Button(t.menuPlayClick) {
                    if let url = vm.outputClickWavURL {
                        player.togglePlay(url: url, label: "click")
                    }
                }
                .keyboardShortcut("3", modifiers: [.command])
                .disabled(vm.outputClickWavURL == nil)

                Divider()

                Button(t.menuStopAll) {
                    player.stop()
                }
                .keyboardShortcut(".", modifiers: [.command])
                .disabled(!player.isPlaying)
            }

            CommandMenu(t.menuLanguage) {
                Button {
                    vm.language = .it
                } label: {
                    Text(vm.language == .it ? "✓ 🇮🇹 Italiano" : "   🇮🇹 Italiano")
                }
                .keyboardShortcut("i", modifiers: [.command, .option])

                Button {
                    vm.language = .en
                } label: {
                    Text(vm.language == .en ? "✓ 🇬🇧 English" : "   🇬🇧 English")
                }
                .keyboardShortcut("e", modifiers: [.command, .option])

                Divider()

                Button(t.menuDonate) {
                    vm.openKofiDonation()
                }
                .keyboardShortcut("d", modifiers: [.command, .shift])
            }
        }
    }
}
