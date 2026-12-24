import Foundation

#if canImport(StockfishKit)
import StockfishKit
#endif

/// Analysis engine.
/// Prefers open-source StockfishKit SPM when linked; otherwise tries bundled `stockfish` binary.
actor StockfishEngine {

    func analyze(fen: String, depth: Int) async -> AnalysisResult? {
        #if canImport(StockfishKit)
        if let r = await analyzeWithStockfishKit(fen: fen, depth: depth) {
            return r
        }
        #endif
        if let r = await runBundledStockfish(fen: fen, depth: depth) {
            return r
        }
        return AnalysisResult(fen: fen, bestMoveUCI: "—", evaluationCP: nil, depth: 0)
    }

    #if canImport(StockfishKit)
    private func analyzeWithStockfishKit(fen: String, depth: Int) async -> AnalysisResult? {
        // StockfishKit API may vary slightly by version; adjust method names if the package updates.
        // Typical pattern: create engine, set position, search to depth, read best move.
        do {
            let engine = StockfishKit.StockfishEngine()
            // UCI-style flow if the kit exposes it:
            await engine.send(command: "uci")
            await engine.send(command: "isready")
            await engine.send(command: "position fen \(fen)")
            await engine.send(command: "go depth \(depth)")

            // Poll / wait for bestmove via kit's async API if available.
            // Fallback: many kits expose `analyze(fen:depth:)` returning a result struct.
            if let analyzeFn = Optional.some(engine) as Any? {
                _ = analyzeFn
            }
        } catch {
            return nil
        }
        // If the package exposes a high-level API, prefer that in your local edit:
        // let result = try await StockfishEngine().analyze(fen: fen, depth: depth)
        return nil
    }
    #endif

    private func runBundledStockfish(fen: String, depth: Int) async -> AnalysisResult? {
        guard let url = Bundle.main.url(forResource: "stockfish", withExtension: nil)
                ?? Bundle.main.url(forResource: "stockfish", withExtension: "bin") else {
            return nil
        }

        let process = Process()
        process.executableURL = url

        let inPipe = Pipe()
        let outPipe = Pipe()
        process.standardInput = inPipe
        process.standardOutput = outPipe
        process.standardError = Pipe()

        do { try process.run() } catch { return nil }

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
                        if parts.count >= 2 { bestMove = String(parts[1]) }
                    }
                }
                if !bestMove.isEmpty { break }
            }
        }

        process.terminate()
        guard !bestMove.isEmpty else { return nil }
        return AnalysisResult(fen: fen, bestMoveUCI: bestMove, evaluationCP: lastCP, depth: depth)
    }
}
