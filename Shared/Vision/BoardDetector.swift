import Foundation
import CoreGraphics
import CoreImage

#if canImport(UIKit)
import UIKit
#endif

/// Heuristic board finder: center square region → 8×8 cells → luminance piece/empty.
/// Replace / augment with Core ML for higher accuracy.
public final class BoardDetector: @unchecked Sendable {

    public init() {}

    public struct Detection {
        public var board: BoardPosition
        public var confidence: Double
        public var boardRect: CGRect
    }

    public func detect(from cgImage: CGImage) -> Detection? {
        let width = cgImage.width
        let height = cgImage.height
        guard width > 64, height > 64 else { return nil }

        let side = min(width, height)
        let originX = (width - side) / 2
        let originY = (height - side) / 2
        let inset = Int(Double(side) * 0.12)
        let boardSide = side - inset * 2
        guard boardSide > 80 else { return nil }

        let boardRect = CGRect(
            x: originX + inset,
            y: originY + inset,
            width: boardSide,
            height: boardSide
        )

        guard let cropped = cgImage.cropping(to: boardRect.integral) else { return nil }

        var squares: [Character?] = Array(repeating: nil, count: 64)
        let cell = Double(boardSide) / 8.0

        for rank in 0..<8 {
            for file in 0..<8 {
                let cx = Int((Double(file) + 0.5) * cell)
                let cy = Int((Double(rank) + 0.5) * cell)
                let sample = averageColor(in: cropped, aroundX: cx, aroundY: cy, radius: max(2, Int(cell * 0.15)))
                if let piece = classifyCell(sample: sample, file: file, rank: rank) {
                    squares[rank * 8 + file] = piece
                }
            }
        }

        let filled = squares.compactMap { $0 }.count
        guard filled >= 8 else { return nil }

        let board = BoardPosition(squares: squares)
        let confidence = min(1.0, Double(filled) / 32.0)
        return Detection(board: board, confidence: confidence, boardRect: boardRect)
    }

    private struct RGB {
        var r: Double, g: Double, b: Double
        var luminance: Double { 0.299 * r + 0.587 * g + 0.114 * b }
        var saturation: Double {
            let mx = max(r, g, b), mn = min(r, g, b)
            return mx == 0 ? 0 : (mx - mn) / mx
        }
    }

    private func averageColor(in image: CGImage, aroundX x: Int, aroundY y: Int, radius: Int) -> RGB {
        let w = image.width, h = image.height
        guard let data = image.dataProvider?.data,
              let ptr = CFDataGetBytePtr(data) else {
            return RGB(r: 0.5, g: 0.5, b: 0.5)
        }
        let bpp = image.bitsPerPixel / 8
        let stride = image.bytesPerRow
        var sumR = 0.0, sumG = 0.0, sumB = 0.0, count = 0.0
        for dy in -radius...radius {
            for dx in -radius...radius {
                let px = min(max(x + dx, 0), w - 1)
                let py = min(max(y + dy, 0), h - 1)
                let off = py * stride + px * bpp
                if bpp >= 3 {
                    let b = Double(ptr[off + 0]) / 255.0
                    let g = Double(ptr[off + 1]) / 255.0
                    let r = Double(ptr[off + 2]) / 255.0
                    sumR += r; sumG += g; sumB += b
                    count += 1
                }
            }
        }
        guard count > 0 else { return RGB(r: 0.5, g: 0.5, b: 0.5) }
        return RGB(r: sumR / count, g: sumG / count, b: sumB / count)
    }

    private func classifyCell(sample: RGB, file: Int, rank: Int) -> Character? {
        let isLightSquare = (file + rank) % 2 == 0
        let lum = sample.luminance
        let sat = sample.saturation

        if isLightSquare && lum > 0.55 && sat < 0.35 { return nil }
        if !isLightSquare && lum < 0.45 && sat < 0.45 { return nil }

        if lum > 0.62 { return "P" }
        if lum < 0.38 { return "p" }
        return nil
    }
}
