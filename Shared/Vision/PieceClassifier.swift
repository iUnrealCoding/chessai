import Foundation
import CoreGraphics

public protocol PieceClassifying: Sendable {
    func classify(cell: CGImage) -> Character?
}

public struct LuminancePieceClassifier: PieceClassifying {
    public init() {}

    public func classify(cell: CGImage) -> Character? {
        guard let data = cell.dataProvider?.data,
              let ptr = CFDataGetBytePtr(data) else { return nil }
        let bpp = max(1, cell.bitsPerPixel / 8)
        let stride = cell.bytesPerRow
        var sum = 0.0, n = 0.0
        let step = max(1, min(cell.width, cell.height) / 8)
        for y in stride(from: 0, to: cell.height, by: step) {
            for x in stride(from: 0, to: cell.width, by: step) {
                let off = y * stride + x * bpp
                if bpp >= 3 {
                    let b = Double(ptr[off])
                    let g = Double(ptr[off + 1])
                    let r = Double(ptr[off + 2])
                    sum += 0.299 * r + 0.587 * g + 0.114 * b
                    n += 1
                }
            }
        }
        guard n > 0 else { return nil }
        let lum = (sum / n) / 255.0
        if lum > 0.7 { return "P" }
        if lum < 0.3 { return "p" }
        return nil
    }
}
