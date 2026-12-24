import Foundation

public enum PieceLetter: String, CaseIterable {
    case wp = "P", wn = "N", wb = "B", wr = "R", wq = "Q", wk = "K"
    case bp = "p", bn = "n", bb = "b", br = "r", bq = "q", bk = "k"

    public var isWhite: Bool { rawValue == rawValue.uppercased() }
}

public struct BoardPosition: Equatable, Sendable {
    public var squares: [Character?]

    public init(squares: [Character?] = Array(repeating: nil, count: 64)) {
        precondition(squares.count == 64)
        self.squares = squares
    }

    public subscript(row: Int, file: Int) -> Character? {
        get { squares[row * 8 + file] }
        set { squares[row * 8 + file] = newValue }
    }

    public func fenPlacement() -> String {
        var ranks: [String] = []
        for r in 0..<8 {
            var empty = 0
            var part = ""
            for f in 0..<8 {
                if let p = self[r, f] {
                    if empty > 0 { part += "\(empty)"; empty = 0 }
                    part.append(p)
                } else {
                    empty += 1
                }
            }
            if empty > 0 { part += "\(empty)" }
            ranks.append(part)
        }
        return ranks.joined(separator: "/")
    }

    public func fen(sideToMove: String = "w") -> String {
        "\(fenPlacement()) \(sideToMove) - - 0 1"
    }
}

public struct AnalysisResult: Equatable, Sendable {
    public var fen: String
    public var bestMoveUCI: String
    public var evaluationCP: Int?
    public var depth: Int
    public var updatedAt: Date

    public init(
        fen: String,
        bestMoveUCI: String,
        evaluationCP: Int? = nil,
        depth: Int = 0,
        updatedAt: Date = Date()
    ) {
        self.fen = fen
        self.bestMoveUCI = bestMoveUCI
        self.evaluationCP = evaluationCP
        self.depth = depth
        self.updatedAt = updatedAt
    }

    public var bestMoveDisplay: String {
        guard bestMoveUCI.count >= 4 else { return bestMoveUCI }
        let a = bestMoveUCI.prefix(2)
        let b = bestMoveUCI.dropFirst(2).prefix(2)
        return "\(a) → \(b)"
    }
}

public enum StudyCamShared {
    /// Must match App Group in entitlements / Xcode.
    public static let appGroupId = "group.com.chessai.ChessStudyCam"
    public static let latestFenKey = "latestFen"
    public static let latestImageBookmark = "latestFrame"
    public static let analysisJSONKey = "analysisJSON"
}
