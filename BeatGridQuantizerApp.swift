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

    var shortLabel: String {
        switch self {
        case .it: return "IT"
        case .en: return "EN"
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
    var menuDonate: String { t("☕ Fai una Donazione con PayPal…", "☕ Donate with PayPal…") }
    var donateBtn: String { t("☕ Offrimi un caffè (PayPal)", "☕ Donate (PayPal)") }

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
    var metricTotalBeats: String { t("Battiti Totali", "Total Beats") }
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
            "File selezionato: \(filename)\nPremi 'Metti in Griglia BPM' per avviare l'analisi e il warping.",
            "Selected file: \(filename)\nClick 'Quantize to BPM Grid' to start beat analysis and warping."
        )
    }
    func startingProcessLog(_ filename: String) -> String {
        t(
            "Avvio elaborazione su \(filename)...\n",
            "Starting processing on \(filename)...\n"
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

class AudioPlayerManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying: Bool = false
    @Published var activeTrackLabel: String = ""
    private var player: AVAudioPlayer?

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
        } catch {
            print("Audio playback error: \(error)")
        }
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
        activeTrackLabel = ""
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async {
            self.isPlaying = false
            self.activeTrackLabel = ""
        }
    }
}

// MARK: - Main ViewModel

class BeatGridViewModel: ObservableObject {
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
            } else if let url = inputFileURL, outputWavURL == nil && !isProcessing {
                statusLog = l10n.fileSelectedLog(url.lastPathComponent)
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

    @Published var isProcessing: Bool = false
    @Published var statusLog: String = ""
    @Published var detectedBPMText: String = "—"
    @Published var detectedBeatsCount: String = "—"
    @Published var bpmVariationText: String = "—"

    @Published var outputWavURL: URL? = nil
    @Published var outputClickWavURL: URL? = nil
    @Published var outputCsvURL: URL? = nil
    @Published var beatRows: [BeatRow] = []
    @Published var isDropTargeted: Bool = false

    let projectDir: String = {
        let fm = FileManager.default
        let execURL = Bundle.main.executableURL ?? URL(fileURLWithPath: CommandLine.arguments[0])
        let bundleParent = execURL
            .deletingLastPathComponent() // MacOS
            .deletingLastPathComponent() // Contents
            .deletingLastPathComponent() // BeatGrid Quantizer.app
            .deletingLastPathComponent() // Cartella esterna
        if fm.fileExists(atPath: bundleParent.appendingPathComponent("beat_grid_quantizer.py").path) {
            return bundleParent.path
        }
        return "/Users/lucioardito/.gemini/antigravity/scratch/audio-beat-grid"
    }()

    var scriptPath: String {
        let fm = FileManager.default
        if let bundledScript = Bundle.main.resourceURL?.appendingPathComponent("beat_grid_quantizer.py").path,
           fm.fileExists(atPath: bundledScript) {
            return bundledScript
        }
        let externalScript = "\(projectDir)/beat_grid_quantizer.py"
        if fm.fileExists(atPath: externalScript) {
            return externalScript
        }
        return "/Users/lucioardito/.gemini/antigravity/scratch/audio-beat-grid/beat_grid_quantizer.py"
    }

    var pythonBin: String {
        let fm = FileManager.default
        let candidates = [
            "\(projectDir)/.venv/bin/python3.12",
            "\(projectDir)/.venv/bin/python3",
            "/Users/lucioardito/.gemini/antigravity/scratch/audio-beat-grid/.venv/bin/python3.12",
            "/Users/lucioardito/.gemini/antigravity/scratch/audio-beat-grid/.venv/bin/python3",
            "/opt/homebrew/bin/python3.12",
            "/opt/homebrew/bin/python3",
            "/usr/local/bin/python3"
        ]
        for path in candidates where fm.fileExists(atPath: path) {
            return path
        }
        return "/usr/bin/python3"
    }

    init() {
        self.statusLog = L10n(lang: self.language).initialStatusLog
    }

    func selectFile() {
        let panel = NSOpenPanel()
        panel.title = l10n.openPanelTitle
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio, .mp3, .wav, .aiff]
        if panel.runModal() == .OK, let url = panel.url {
            setInputFile(url)
        }
    }

    func setInputFile(_ url: URL) {
        inputFileURL = url
        outputWavURL = nil
        outputClickWavURL = nil
        outputCsvURL = nil
        beatRows = []
        detectedBPMText = "—"
        detectedBeatsCount = "—"
        bpmVariationText = "—"
        statusLog = l10n.fileSelectedLog(url.lastPathComponent)
    }

    func runQuantization(player: AudioPlayerManager) {
        guard let inputURL = inputFileURL else { return }
        player.stop()
        isProcessing = true
        statusLog = l10n.startingProcessLog(inputURL.lastPathComponent)
        outputWavURL = nil
        outputClickWavURL = nil
        outputCsvURL = nil
        beatRows = []

        var args: [String] = [scriptPath, inputURL.path]
        if !autoDetectBPM {
            args.append(contentsOf: ["--bpm", String(format: "%.2f", customBPM)])
        }
        args.append(contentsOf: ["--hint-bpm", String(format: "%.1f", hintBPM)])
        args.append(contentsOf: ["--strength", String(format: "%.2f", strength)])
        args.append(contentsOf: ["--beats-per-bar", "\(beatsPerBar)"])
        if trimStart {
            args.append("--trim-start")
        }
        if generateClickTrack {
            args.append("--click")
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: self.pythonBin)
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
                let output = String(data: data, encoding: .utf8) ?? ""

                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.statusLog = output
                    self.parseScriptOutput(output)
                }
            } catch {
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.statusLog = self.l10n.executionErrorLog(error.localizedDescription)
                }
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

    func openPayPalDonation() {
        let urlString = "https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=lucioardito%40gmail.com&item_name=Support+Lucio+Ardito+BeatGrid+Studio&currency_code=EUR"
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
}

// MARK: - UI Views

struct ContentView: View {
    @ObservedObject var vm: BeatGridViewModel
    @ObservedObject var player: AudioPlayerManager

    var body: some View {
        let t = vm.l10n

        VStack(spacing: 16) {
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

                // Interactive Language Picker (IT / EN)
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
            .padding(.bottom, 4)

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
                        .font(.system(size: 32))
                        .foregroundStyle(vm.inputFileURL == nil ? Color.secondary : Color.orange)

                    VStack(alignment: .leading, spacing: 4) {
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
                        vm.selectFile()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
            .frame(height: 82)
            .onDrop(of: [.fileURL], isTargeted: $vm.isDropTargeted) { providers in
                guard let provider = providers.first else { return false }
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    if let url = url {
                        DispatchQueue.main.async {
                            vm.setInputFile(url)
                        }
                    }
                }
                return true
            }

            // Settings Panel
            GroupBox(label: Label(t.settingsHeader, systemImage: "slider.horizontal.3")) {
                VStack(spacing: 12) {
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
                                Text("\(Int(vm.strength * 100))%")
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

                        VStack(alignment: .leading, spacing: 8) {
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
                        .disabled(vm.inputFileURL == nil || vm.isProcessing)
                    }
                }
                .padding(8)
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
                    .padding(6)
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
            .frame(minHeight: 190)

            // Footer signature + Donate Button
            HStack {
                Text(t.footerLeft)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    vm.openPayPalDonation()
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
                Text("BeatGrid Studio v1.2 • IT / EN Bilingual Edition • macOS Native")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .frame(minWidth: 880, minHeight: 640)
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
            // Sostituisce "New Window" nel menu File con i comandi Audio
            CommandGroup(replacing: .newItem) {
                Button(t.menuOpenAudio) {
                    vm.selectFile()
                }
                .keyboardShortcut("o", modifiers: [.command])

                Button(t.menuQuantize) {
                    vm.runQuantization(player: player)
                }
                .keyboardShortcut("r", modifiers: [.command])
                .disabled(vm.inputFileURL == nil || vm.isProcessing)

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

            // Menu Riproduzione / Playback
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

            // Menu Lingua / Language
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
                    vm.openPayPalDonation()
                }
                .keyboardShortcut("d", modifiers: [.command, .shift])
            }
        }
    }
}
