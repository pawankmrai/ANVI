import SwiftUI
import PencilKit

struct FreeDrawingView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: FreeDrawingViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Toolbar
                    drawingToolbar

                    // Canvas
                    GeometryReader { geo in
                        FreeDrawCanvasView(
                            drawing: $viewModel.drawing,
                            selectedColor: viewModel.selectedColor,
                            brushSize: viewModel.brushSize,
                            isErasing: viewModel.isErasing
                        )
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
                        .anviShadow(AppTheme.Shadow.medium)
                        .padding(AppTheme.Spacing.md)
                        .onAppear {
                            viewModel.setCanvasSize(geo.size)
                        }
                    }

                    // Bottom bar
                    bottomBar
                }
            }
        }
        .navigationTitle("Free Drawing")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.showResult) {
            if let result = viewModel.recognitionResult {
                ShapeRecognitionResultView(result: result, onDismiss: {
                    viewModel.showResult = false
                })
            }
        }
    }

    private var drawingToolbar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                // Color swatches
                ForEach(viewModel.availableColors, id: \.self) { color in
                    Button {
                        viewModel.selectedColor = color
                        viewModel.isErasing = false
                    } label: {
                        Circle()
                            .fill(Color(uiColor: color))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Circle().stroke(
                                    viewModel.selectedColor == color && !viewModel.isErasing
                                        ? Color(UIColor.label)
                                        : Color.clear,
                                    lineWidth: 3
                                )
                            )
                    }
                    .buttonStyle(BounceButtonStyle(scale: 0.9))
                }

                Divider().frame(height: 28)

                // Brush sizes
                ForEach(viewModel.brushSizes, id: \.self) { size in
                    Button {
                        viewModel.brushSize = size
                    } label: {
                        Circle()
                            .fill(Color(uiColor: viewModel.selectedColor))
                            .frame(width: size * 1.5, height: size * 1.5)
                            .opacity(viewModel.brushSize == size ? 1 : 0.4)
                    }
                    .buttonStyle(BounceButtonStyle(scale: 0.9))
                }

                Divider().frame(height: 28)

                // Eraser
                Button {
                    viewModel.isErasing.toggle()
                } label: {
                    Image(systemName: AppIcons.eraser)
                        .font(.system(size: 20, weight: viewModel.isErasing ? .bold : .regular))
                        .foregroundColor(viewModel.isErasing ? AppTheme.Colors.error : AppTheme.Colors.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(viewModel.isErasing ? AppTheme.Colors.error.opacity(0.1) : .clear)
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
        }
        .background(AppTheme.Colors.surface)
    }

    private var bottomBar: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ANVIButton("Clear", icon: AppIcons.clear, style: .ghost) {
                viewModel.clearDrawing()
            }

            ANVIButton(
                viewModel.isClassifying ? "Thinking..." : "What did I draw? 🤔",
                icon: AppIcons.magic,
                isLoading: viewModel.isClassifying
            ) {
                viewModel.classifyDrawing()
            }
            .disabled(viewModel.drawing.strokes.isEmpty || viewModel.isClassifying)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(AppTheme.Colors.surface)
    }
}

struct ShapeRecognitionResultView: View {
    let result: ShapeClassificationResult
    let onDismiss: () -> Void
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            GradientBackground()
            if showConfetti { ConfettiView().ignoresSafeArea() }

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                Image(systemName: AppIcons.magic)
                    .font(.system(size: 60))
                    .foregroundColor(AppTheme.Colors.drawModule)

                Text("I see a...")
                    .font(AppTheme.Typography.subheading())
                    .foregroundColor(AppTheme.Colors.textSecondary)

                Text(result.label.capitalized)
                    .font(AppTheme.Typography.display())
                    .foregroundColor(AppTheme.Colors.drawModule)

                if result.isConfident {
                    Text("Wow, amazing drawing! 🎨")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                } else {
                    Text("Keep practicing — you're getting better!")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                ANVIButton("Draw Again! 🎨") { onDismiss() }
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .onAppear {
            HapticManager.shared.success()
            if result.isConfident { withAnimation { showConfetti = true } }
        }
    }
}
