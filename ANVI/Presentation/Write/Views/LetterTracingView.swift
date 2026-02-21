import SwiftUI
import PencilKit

struct LetterTracingView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: LetterTracingViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                GradientBackground()

                Group {
                    if layout.canShowSideBySide {
                        HStack(spacing: AppTheme.Spacing.xl) {
                            canvasSection(layout: layout)
                            sidePanel
                        }
                        .padding(AppTheme.Spacing.xl)
                    } else {
                        VStack(spacing: AppTheme.Spacing.lg) {
                            letterGuide
                            canvasSection(layout: layout)
                            StrokeAccuracyBannerView(
                                accuracy: viewModel.currentAccuracy,
                                isOnTrack: viewModel.isOnTrack
                            )
                            bottomActions
                        }
                    }
                }
            }
        }
        .navigationTitle("Trace the letter \(viewModel.letter)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.onAppear() }
        .navigationDestination(isPresented: $viewModel.isCompleted) {
            WriteLessonCompletionView(stars: viewModel.starsEarned, accuracy: viewModel.currentAccuracy)
        }
    }

    private var letterGuide: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            Text(viewModel.letter)
                .font(AppTheme.Typography.phonics(80))
                .foregroundColor(AppTheme.Colors.writeModule.opacity(0.25))
        }
    }

    @ViewBuilder
    private func canvasSection(layout: LayoutContext) -> some View {
        let size = layout.canvasSize

        ZStack {
            // Reference letter ghost (dotted guide)
            Text(viewModel.letter)
                .font(.system(size: size * 0.7, weight: .black, design: .rounded))
                .foregroundColor(AppTheme.Colors.writeModule.opacity(0.08))

            // Grid dots
            TracingGridView(size: size)

            // Drawing canvas
            DrawingCanvasView(
                drawing: $viewModel.drawing,
                tool: PKInkingTool(.pen, color: UIColor(AppTheme.Colors.writeModule), width: size * 0.04),
                backgroundColor: .clear,
                onStrokeCompleted: { points in
                    viewModel.canvasSize = CGSize(width: size, height: size)
                    viewModel.onStrokeCompleted(points: points)
                }
            )
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
        .background(AppTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg))
        .anviShadow(AppTheme.Shadow.medium)
    }

    private var sidePanel: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            letterGuide
            StrokeAccuracyBannerView(accuracy: viewModel.currentAccuracy, isOnTrack: viewModel.isOnTrack)
            Spacer()
            bottomActions
        }
        .frame(width: 240)
    }

    private var bottomActions: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ANVIButton("Clear", icon: AppIcons.eraser, style: .ghost) {
                viewModel.clearDrawing()
            }

            ANVIButton("Done! ✓", style: .primary) {
                viewModel.completeLesson()
            }
            .disabled(viewModel.currentAccuracy < 30)
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.bottom, AppTheme.Spacing.xl)
    }
}

struct TracingGridView: View {
    let size: CGFloat
    private let dotSpacing: CGFloat = 30

    var body: some View {
        Canvas { context, canvasSize in
            let cols = Int(size / dotSpacing)
            let rows = Int(size / dotSpacing)
            for row in 0...rows {
                for col in 0...cols {
                    let x = CGFloat(col) * dotSpacing
                    let y = CGFloat(row) * dotSpacing
                    context.fill(
                        Path(ellipseIn: CGRect(x: x - 2, y: y - 2, width: 4, height: 4)),
                        with: .color(AppTheme.Colors.writeModule.opacity(0.12))
                    )
                }
            }
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
    }
}

struct StrokeAccuracyBannerView: View {
    let accuracy: Double
    let isOnTrack: Bool

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: isOnTrack ? AppIcons.strokeCheck : AppIcons.strokeWrong)
                .foregroundColor(isOnTrack ? AppTheme.Colors.success : AppTheme.Colors.warning)
                .font(.system(size: 20, weight: .bold))

            VStack(alignment: .leading, spacing: 2) {
                Text(isOnTrack ? "Great tracing!" : "Try to stay on the lines")
                    .font(AppTheme.Typography.body(14, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)

                ProgressBarView(
                    value: accuracy / 100,
                    color: isOnTrack ? AppTheme.Colors.success : AppTheme.Colors.warning,
                    height: 6,
                    showLabel: true
                )
            }
        }
        .padding(AppTheme.Spacing.sm)
        .cardStyle()
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
}
