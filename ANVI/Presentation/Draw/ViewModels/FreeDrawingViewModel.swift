import Foundation
import PencilKit
import CoreGraphics
import UIKit
import Observation

@Observable
@MainActor
final class FreeDrawingViewModel {
    var drawing = PKDrawing()
    var selectedColor: UIColor = .systemBlue
    var brushSize: CGFloat = 8
    var isErasing = false
    var recognitionResult: ShapeClassificationResult?
    var isClassifying = false
    var showResult = false

    let availableColors: [UIColor] = [
        .systemBlue, .systemRed, .systemGreen, .systemOrange,
        .systemPurple, .systemPink, .systemYellow, .black, .white
    ]

    let brushSizes: [CGFloat] = [4, 8, 14, 20]

    private let mlService: MLServiceProtocol
    private let recordProgressUseCase: RecordLessonProgressUseCase
    private let profileID: UUID
    private var canvasSize: CGSize = CGSize(width: 300, height: 300)

    init(
        mlService: MLServiceProtocol,
        recordProgressUseCase: RecordLessonProgressUseCase,
        profileID: UUID
    ) {
        self.mlService = mlService
        self.recordProgressUseCase = recordProgressUseCase
        self.profileID = profileID
    }

    func setCanvasSize(_ size: CGSize) {
        canvasSize = size
    }

    func clearDrawing() {
        drawing = PKDrawing()
        recognitionResult = nil
        showResult = false
    }

    func classifyDrawing() {
        guard !drawing.strokes.isEmpty else { return }
        isClassifying = true

        Task {
            // Render to CGImage for CoreML
            let image = drawing.image(from: CGRect(origin: .zero, size: canvasSize), scale: 2.0)
            guard let cgImage = image.cgImage else {
                isClassifying = false
                return
            }
            do {
                let result = try await mlService.classifyShape(image: cgImage)
                recognitionResult = result
                showResult = true
                HapticManager.shared.success()

                if result.isConfident {
                    try? await recordProgressUseCase.execute(
                        profileID: profileID,
                        module: AppConstants.Module.draw,
                        lessonID: "free_draw_\(result.label)",
                        accuracyScore: result.confidence * 100,
                        starsEarned: 2
                    )
                }
            } catch {
                // CoreML model not available — show fallback
                recognitionResult = ShapeClassificationResult(label: "your drawing", confidence: 0.5)
                showResult = true
            }
            isClassifying = false
        }
    }
}
