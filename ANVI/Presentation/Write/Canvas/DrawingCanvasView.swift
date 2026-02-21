import SwiftUI
import PencilKit

/// UIViewRepresentable wrapping PKCanvasView for use in SwiftUI.
/// PencilKit requires adding the PencilKit framework to the Xcode target.
struct DrawingCanvasView: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    var tool: PKTool = PKInkingTool(.pen, color: .systemBlue, width: 8)
    var backgroundColor: UIColor = .systemBackground
    var isErasing: Bool = false
    var onStrokeCompleted: (([CGPoint]) -> Void)?

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.drawing = drawing
        canvas.tool = tool
        canvas.backgroundColor = backgroundColor
        canvas.isOpaque = false
        canvas.delegate = context.coordinator
        canvas.drawingPolicy = .anyInput  // supports both touch and Pencil
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        if canvas.drawing != drawing {
            canvas.drawing = drawing
        }
        canvas.tool = isErasing ? PKEraserTool(.bitmap) : tool
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func clear() {
        drawing = PKDrawing()
    }

    // Returns drawing as a CGImage for CoreML classification
    func renderImage(size: CGSize) -> CGImage? {
        let image = drawing.image(from: CGRect(origin: .zero, size: size), scale: UIScreen.main.scale)
        return image.cgImage
    }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: DrawingCanvasView

        init(_ parent: DrawingCanvasView) {
            self.parent = parent
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            parent.drawing = canvasView.drawing

            // Extract stroke points for validation
            if let lastStroke = canvasView.drawing.strokes.last {
                var points: [CGPoint] = []
                for location in lastStroke.path {
                    points.append(location.location)
                }
                parent.onStrokeCompleted?(points)
            }
        }
    }
}
