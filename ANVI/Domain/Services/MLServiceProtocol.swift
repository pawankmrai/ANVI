import CoreGraphics

protocol MLServiceProtocol: AnyObject {
    func classifyShape(image: CGImage) async throws -> ShapeClassificationResult
    func recognizeObject(image: CGImage) async throws -> ObjectRecognitionResult
    func validateStroke(
        drawnPoints: [CGPoint],
        referencePath: TracingPath,
        frameSize: CGSize
    ) -> StrokeValidationResult
}
