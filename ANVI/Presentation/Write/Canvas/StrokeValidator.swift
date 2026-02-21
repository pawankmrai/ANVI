import CoreGraphics
import Foundation

/// Validates drawn strokes against reference tracing paths.
/// This is a geometric approach — no CoreML needed.
/// Pattern adapted from KidsAdventureApp TracingViewModel.swift
final class StrokeValidator {
    private let mlService: MLServiceProtocol

    init(mlService: MLServiceProtocol) {
        self.mlService = mlService
    }

    func validate(
        drawnPoints: [CGPoint],
        referencePath: TracingPath,
        canvasSize: CGSize
    ) -> StrokeValidationResult {
        mlService.validateStroke(
            drawnPoints: drawnPoints,
            referencePath: referencePath,
            frameSize: canvasSize
        )
    }

    // Real-time feedback: are recent points on-track?
    func isCurrentPositionOnTrack(
        point: CGPoint,
        referencePath: TracingPath,
        canvasSize: CGSize,
        tolerance: CGFloat? = nil
    ) -> Bool {
        let tol = tolerance ?? canvasSize.width * 0.08
        let referencePoints = sampleReferencePath(path: referencePath, in: canvasSize)
        let minDist = referencePoints.map { point.distance(to: $0) }.min() ?? CGFloat.infinity
        return minDist <= tol
    }

    private func sampleReferencePath(path: TracingPath, in size: CGSize, steps: Int = 60) -> [CGPoint] {
        let scaleX = size.width / max(path.boundingBox.cgRect.width, 1)
        let scaleY = size.height / max(path.boundingBox.cgRect.height, 1)
        var points: [CGPoint] = []
        var current = CGPoint.zero

        for command in path.commands {
            switch command.type {
            case "moveTo":
                current = CGPoint(x: command.x * scaleX, y: command.y * scaleY)
                points.append(current)
            case "lineTo":
                let target = CGPoint(x: command.x * scaleX, y: command.y * scaleY)
                for i in 0...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    points.append(CGPoint(
                        x: current.x + (target.x - current.x) * t,
                        y: current.y + (target.y - current.y) * t
                    ))
                }
                current = target
            default:
                break
            }
        }
        return points
    }
}
