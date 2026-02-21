import CoreGraphics
import Foundation
import OSLog

final class MLService: MLServiceProtocol {
    // CoreML wrappers — initialized lazily; will fail gracefully if models not bundled yet
    private var shapeClassifier: ShapeClassifierWrapper?
    private var objectRecognizer: ObjectRecognizerWrapper?

    init() {
        do {
            shapeClassifier = try ShapeClassifierWrapper()
            objectRecognizer = try ObjectRecognizerWrapper()
            Logger.ml.info("CoreML models loaded successfully")
        } catch {
            Logger.ml.warning("CoreML models not available: \(error) — ML features will be limited")
        }
    }

    func classifyShape(image: CGImage) async throws -> ShapeClassificationResult {
        guard let classifier = shapeClassifier else {
            // Fallback: return unknown with low confidence
            return ShapeClassificationResult(label: "unknown", confidence: 0)
        }
        return try await Task.detached(priority: .userInitiated) {
            try classifier.predict(image: image)
        }.value
    }

    func recognizeObject(image: CGImage) async throws -> ObjectRecognitionResult {
        guard let recognizer = objectRecognizer else {
            return ObjectRecognitionResult(label: "unknown", confidence: 0)
        }
        return try await Task.detached(priority: .userInitiated) {
            try recognizer.predict(image: image)
        }.value
    }

    // MARK: - Stroke Validation (geometric, no CoreML)
    func validateStroke(
        drawnPoints: [CGPoint],
        referencePath: TracingPath,
        frameSize: CGSize
    ) -> StrokeValidationResult {
        guard !drawnPoints.isEmpty else {
            return StrokeValidationResult(accuracyScore: 0, isOnTrack: false, offTrackSegments: [])
        }

        let referencePoints = sampleReferencePoints(from: referencePath, in: frameSize, count: 100)
        let threshold: CGFloat = frameSize.width * 0.08    // 8% of canvas width = tolerance

        var onTrackCount = 0
        var offTrackSegments: [CGRect] = []

        for point in drawnPoints {
            let minDist = referencePoints.map { point.distance(to: $0) }.min() ?? CGFloat.infinity
            if minDist <= threshold {
                onTrackCount += 1
            } else {
                let rect = CGRect(x: point.x - 10, y: point.y - 10, width: 20, height: 20)
                offTrackSegments.append(rect)
            }
        }

        let ratio = Double(onTrackCount) / Double(drawnPoints.count)
        let accuracyScore = min(100, ratio * 100)
        let isOnTrack = accuracyScore >= 70

        return StrokeValidationResult(
            accuracyScore: accuracyScore,
            isOnTrack: isOnTrack,
            offTrackSegments: offTrackSegments
        )
    }

    // MARK: - Reference Path Sampling
    private func sampleReferencePoints(
        from path: TracingPath,
        in frameSize: CGSize,
        count: Int
    ) -> [CGPoint] {
        var points: [CGPoint] = []
        var current = CGPoint.zero

        let scaleX = frameSize.width / path.boundingBox.cgRect.width
        let scaleY = frameSize.height / path.boundingBox.cgRect.height

        for command in path.commands {
            switch command.type {
            case "moveTo":
                current = CGPoint(x: command.x * scaleX, y: command.y * scaleY)
                points.append(current)
            case "lineTo":
                let target = CGPoint(x: command.x * scaleX, y: command.y * scaleY)
                let steps = 10
                for i in 0...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    points.append(CGPoint(
                        x: current.x + (target.x - current.x) * t,
                        y: current.y + (target.y - current.y) * t
                    ))
                }
                current = target
            case "curveTo":
                if let cx1 = command.cx1, let cy1 = command.cy1,
                   let cx2 = command.cx2, let cy2 = command.cy2 {
                    let cp1 = CGPoint(x: cx1 * scaleX, y: cy1 * scaleY)
                    let cp2 = CGPoint(x: cx2 * scaleX, y: cy2 * scaleY)
                    let target = CGPoint(x: command.x * scaleX, y: command.y * scaleY)
                    let steps = 20
                    for i in 0...steps {
                        let t = CGFloat(i) / CGFloat(steps)
                        points.append(cubicBezier(t: t, p0: current, p1: cp1, p2: cp2, p3: target))
                    }
                    current = target
                }
            default:
                break
            }
        }
        return points
    }

    private func cubicBezier(t: CGFloat, p0: CGPoint, p1: CGPoint, p2: CGPoint, p3: CGPoint) -> CGPoint {
        let mt = 1 - t
        let x = mt*mt*mt*p0.x + 3*mt*mt*t*p1.x + 3*mt*t*t*p2.x + t*t*t*p3.x
        let y = mt*mt*mt*p0.y + 3*mt*mt*t*p1.y + 3*mt*t*t*p2.y + t*t*t*p3.y
        return CGPoint(x: x, y: y)
    }
}
