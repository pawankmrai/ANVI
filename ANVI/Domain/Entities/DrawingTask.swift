import Foundation
import CoreGraphics

struct DrawingTask: Identifiable, Codable {
    let id: String
    let title: String           // "Draw a cat"
    let prompt: String          // avatar's instruction
    let targetObject: String    // "cat"
    let guidanceSteps: [String] // step-by-step hints
    let difficulty: String
    let ageGroup: String
}

struct TracingPath: Codable {
    let letter: String
    let commands: [TracingCommand]
    let boundingBox: CodableRect
    let totalLength: Double     // approximate pixel length along path
}

struct TracingCommand: Codable {
    let type: String            // "moveTo", "lineTo", "curveTo"
    let x: Double
    let y: Double
    let cx1: Double?            // control point 1 (curveTo)
    let cy1: Double?
    let cx2: Double?            // control point 2 (curveTo)
    let cy2: Double?
}

struct CodableRect: Codable {
    let x: Double
    let y: Double
    let width: Double
    let height: Double

    var cgRect: CGRect {
        CGRect(x: x, y: y, width: width, height: height)
    }
}

struct ShapeClassificationResult {
    let label: String
    let confidence: Double
    var isConfident: Bool { confidence >= AppConstants.ML.minimumConfidence }
}

struct ObjectRecognitionResult {
    let label: String
    let confidence: Double
    var isConfident: Bool { confidence >= AppConstants.ML.minimumConfidence }
}

struct StrokeValidationResult {
    let accuracyScore: Double   // 0.0 – 100.0
    let isOnTrack: Bool
    let offTrackSegments: [CGRect]
    var starsEarned: Int {
        if accuracyScore >= 90 { return 3 }
        if accuracyScore >= 70 { return 2 }
        if accuracyScore >= 50 { return 1 }
        return 0
    }
}
