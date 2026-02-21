import CoreML
import CoreGraphics
import Vision

/// Wraps the ObjectRecognizer.mlmodel CoreML model.
/// The model file must be added to the Xcode target for this to work at runtime.
final class ObjectRecognizerWrapper {
    private let model: MLModel

    init() throws {
        // When ObjectRecognizer.mlmodel is added to the Xcode target, Xcode auto-generates
        // a Swift class named ObjectRecognizer. Uncomment below once model is added:
        // let config = MLModelConfiguration()
        // config.computeUnits = .cpuAndNeuralEngine
        // model = try ObjectRecognizer(configuration: config).model

        // Placeholder until model is bundled:
        throw MLModelError.modelNotAvailable
    }

    func predict(image: CGImage) throws -> ObjectRecognitionResult {
        var result = ObjectRecognitionResult(label: "unknown", confidence: 0)

        let request = VNCoreMLRequest(model: try VNCoreMLModel(for: model)) { request, _ in
            guard let observations = request.results as? [VNClassificationObservation],
                  let top = observations.first else { return }
            result = ObjectRecognitionResult(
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
