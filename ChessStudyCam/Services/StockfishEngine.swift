import Foundation

/// Thin wrapper around a Stockfish process or in-process port.
/// Looks for `stockfish` in the app bundle. If missing, returns FEN-only placeholder.
actor StockfishEngine {

    func analyze(fen: String, depth: Int) async -> AnalysisResult? {
        if let fromBinary = await runBundledStockfish(fen: fen, depth: depth) {
            return fromBinary
        }
        return AnalysisResult(fen: fen, bestMoveUCI: "—", evaluationCP: nil, depth: 0)
    }

    private func runBundledStockfish(fen: String, depth: Int) async -> AnalysisResult? {
        guard let url = Bundle.main.url(forResource: "stockfish", withExtension: nil)
                ?? Bundle.main.url(forResource: "stockfish", withExtension: "bin") else {
            return nil
        }

        let process = Process()
        process.executableURL = url
        process.arguments = []

        let inPipe = Pipe()
        let outPipe = Pipe()
        process.standardInput = inPipe
        process.standardOutput = outPipe
        process.standardError = Pipe()

        do {
            try process.run()
        } catch {
            return nil
        }

        let commands = "uci\nisready\nposition fen \(fen)\ngo depth \(depth)\n"
        inPipe.fileHandleForWriting.write(commands.data(using: .utf8)!)

        let handle = outPipe.fileHandleForReading
        var collected = ""
        let deadline = Date().addingTimeInterval(8)
        var bestMove = ""
        var lastCP: Int?

        while Date() < deadline {
            let data = handle.availableData
            if data.isEmpty {
                try? await Task.sleep(nanoseconds: 30_000_000)
                if !process.isRunning && bestMove.isEmpty { break }
                continue
            }
            if let s = String(data: data, encoding: .utf8) {
                collected += s
                for line in collected.split(whereSeparator: \.isNewline) {
                    let str = String(line)
                    if str.hasPrefix("info"), str.contains("score cp") {
                        if let r = str.range(of: "score cp ") {
                            let rest = str[r.upperBound...]
                            if let val = Int(rest.split(separator: " ").first ?? "") {
                                lastCP = val
                            }
                        }
                    }
                    if str.hasPrefix("bestmove") {
                        let parts = str.split(separator: " ")
                        if parts.count >= 2 {
                            bestMove = String(parts[1])
                        }
                    }
                }
                if !bestMove.isEmpty { break }
            }
        }

        process.terminate()
        guard !bestMove.isEmpty else { return nil }
        return AnalysisResult(
            fen: fen,
            bestMoveUCI: bestMove,
            evaluationCP: lastCP,
            depth: depth
        )
    }
}
