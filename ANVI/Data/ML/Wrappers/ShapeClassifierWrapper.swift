import CoreML
import CoreGraphics
import Vision

/// Wraps the ShapeClassifier.mlmodel CoreML model.
/// The model file must be added to the Xcode target for this to work at runtime.
/// During development without the model, classifyShape() returns a fallback result.
final class ShapeClassifierWrapper {
    // MLModel is loaded lazily — will throw if ShapeClassifier.mlmodel is not in bundle
    private let model: MLModel

    init() throws {
        // When ShapeClassifier.mlmodel is added to the Xcode target, Xcode auto-generates
        // a Swift class named ShapeClassifier. Uncomment below once model is added:
        // let config = MLModelConfiguration()
        // config.computeUnits = .cpuAndNeuralEngine
        // model = try ShapeClassifier(configuration: config).model

        // Placeholder until model is bundled:
        throw MLModelError.modelNotAvailable
    }

    func predict(image: CGImage) throws -> ShapeClassificationResult {
        // Using Vision framework for CoreML inference
        var result = ShapeClassificationResult(label: "unknown", confidence: 0)

        let request = VNCoreMLRequest(model: try VNCoreMLModel(for: model)) { request, _ in
            guard let observations = request.results as? [VNClassificationObservation],
                  let top = observations.first else { return }
            result = ShapeClassificationResult(
                label: top.identifier,
                confidence: Double(top.confidence)
            )
        }

        request.imageCropAndScaleOption = .scaleFit
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        try handler.perform([request])
        return result
    }
}

enum MLModelError: LocalizedError {
    case modelNotAvailable

    var errorDescription: String? {
        "CoreML model is not bundled. Add ShapeClassifier.mlmodel to the Xcode target."
    }
}
