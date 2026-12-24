import Foundation
import Combine

@MainActor
final class AnalysisStore: ObservableObject {
    @Published var latestFen: String = ""
    @Published var confidence: Double = 0
    @Published var result: AnalysisResult?
    @Published var status: String = "Idle — start Screen Broadcast, then open a chess board"
    @Published var depth: Int = 12
    @Published var isAnalyzing: Bool = false

    private var timer: Timer?
    private let engine = StockfishEngine()
    private var lastAnalyzedFen: String = ""

    func startPolling() {
        stopPolling()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.pollShared()
            }
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    private func pollShared() {
        guard let defaults = UserDefaults(suiteName: StudyCamShared.appGroupId) else {
            status = "App Group not configured — set group id in StudyCamShared + Xcode"
            return
        }
        guard let fen = defaults.string(forKey: StudyCamShared.latestFenKey), !fen.isEmpty else {
            return
        }
        confidence = defaults.double(forKey: "latestConfidence")
        if fen != latestFen {
            latestFen = fen
            status = "Board updated"
            Task { await analyzeIfNeeded(fen: fen) }
        }
    }

    func analyzeIfNeeded(fen: String) async {
        guard fen != lastAnalyzedFen else { return }
        lastAnalyzedFen = fen
        isAnalyzing = true
        status = "Analyzing…"
        let depth = self.depth
        let analysis = await engine.analyze(fen: fen, depth: depth)
        result = analysis
        isAnalyzing = false
        status = analysis == nil ? "Engine unavailable — add Stockfish binary" : "OK"
    }

    func forceAnalyze() async {
        guard !latestFen.isEmpty else {
            status = "No FEN yet — start broadcast over a board"
            return
        }
        lastAnalyzedFen = ""
        await analyzeIfNeeded(fen: latestFen)
    }
}
