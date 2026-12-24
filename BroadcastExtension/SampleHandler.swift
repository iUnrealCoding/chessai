import ReplayKit
import CoreVideo
import CoreImage
import UIKit

/// Broadcast Upload Extension: receives screen frames while user records.
/// Writes latest FEN into the App Group so the main app can analyze.
class SampleHandler: RPBroadcastSampleHandler {

    private let detector = BoardDetector()
    private var lastProcessTime: CFTimeInterval = 0
    private let minInterval: CFTimeInterval = 0.45
    private let ciContext = CIContext()

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {}
    override func broadcastPaused() {}
    override func broadcastResumed() {}
    override func broadcastFinished() {}

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }

        let now = CACurrentMediaTime()
        guard now - lastProcessTime >= minInterval else { return }
        lastProcessTime = now

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }

        guard let detection = detector.detect(from: cgImage) else { return }

        let fen = detection.board.fen(sideToMove: "w")
        writeShared(fen: fen, confidence: detection.confidence)
    }

    private func writeShared(fen: String, confidence: Double) {
        guard let defaults = UserDefaults(suiteName: StudyCamShared.appGroupId) else { return }
        defaults.set(fen, forKey: StudyCamShared.latestFenKey)
        defaults.set(confidence, forKey: "latestConfidence")
        defaults.set(Date().timeIntervalSince1970, forKey: "latestTimestamp")
        defaults.synchronize()
    }
}
