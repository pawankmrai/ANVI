import SwiftUI

struct StoryReaderView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: StoryReaderViewModel

    var body: some View {
        AdaptiveLayoutContainer { layout in
            ZStack {
                GradientBackground()

                if layout.canShowSideBySide {
                    // iPad side-by-side layout
                    HStack(spacing: AppTheme.Spacing.xl) {
                        storyContent(layout: layout)
                            .frame(maxWidth: .infinity)
                        avatarPanel
                            .frame(width: 280)
                    }
                    .padding(AppTheme.Spacing.xl)
                } else {
                    // iPhone stack layout
                    VStack(spacing: 0) {
                        controlBar
                        storyContent(layout: layout)
                    }
                }
            }
        }
        .navigationTitle(viewModel.currentPage.map { _ in "Story" } ?? "Story")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { viewModel.stopReading() }
    }

    private var controlBar: some View {
        HStack {
            Text("Page \(viewModel.currentPageIndex + 1)")
                .font(AppTheme.Typography.body(14, weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            Spacer()

            ProgressBarView(value: viewModel.progress, color: AppTheme.Colors.readModule, height: 6)
                .frame(width: 120)
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.vertical, AppTheme.Spacing.sm)
    }

    @ViewBuilder
    private func storyContent(layout: LayoutContext) -> some View {
        if let page = viewModel.currentPage {
            VStack(spacing: AppTheme.Spacing.lg) {
                // Story image placeholder
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.lg)
                    .fill(AppTheme.Colors.backgroundSecondary)
                    .frame(height: layout.isIPad ? 300 : 200)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(AppTheme.Colors.textSecondary.opacity(0.5))
                    )

                // Story text with highlight
                HighlightedTextView(
                    text: page.text,
                    highlightedRange: viewModel.highlightedRange
                )
                .font(AppTheme.Typography.body(layout.isIPad ? 20 : 17))
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.Spacing.lg)

                // Controls
                HStack(spacing: AppTheme.Spacing.lg) {
                    if viewModel.currentPageIndex > 0 {
                        ANVIIconButton(AppIcons.back, color: AppTheme.Colors.textSecondary) {
                            viewModel.previousPage()
                        }
                    }

                    // Read aloud button
                    Button {
                        if viewModel.isReading {
                            viewModel.stopReading()
                        } else {
                            viewModel.readCurrentPage()
                        }
                    } label: {
                        HStack(spacing: AppTheme.Spacing.xs) {
                            Image(systemName: viewModel.isReading ? AppIcons.stop : AppIcons.play)
                            Text(viewModel.isReading ? "Stop" : "Read to me")
                        }
                        .font(AppTheme.Typography.body(15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .padding(.vertical, AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.readModule)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(BounceButtonStyle(scale: 0.95))

                    ANVIIconButton(
                        viewModel.isLastPage ? "checkmark" : "chevron.right",
                        color: AppTheme.Colors.readModule
                    ) {
                        viewModel.nextPage()
                    }
                }
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
    }

    private var avatarPanel: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Spacer()
            Image(systemName: "🤖")
                .font(.system(size: 80))
            Text("Reading with you!")
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textSecondary)
            Spacer()
        }
        .frame(maxHeight: .infinity)
        .background(AppTheme.Colors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.xl))
    }
}

// Highlights text during TTS reading
struct HighlightedTextView: View {
    let text: String
    let highlightedRange: NSRange?

    var body: some View {
        if let range = highlightedRange, let swiftRange = Range(range, in: text) {
            Text(text[..<swiftRange.lowerBound])
                + Text(text[swiftRange]).foregroundColor(AppTheme.Colors.readModule).bold()
                + Text(text[swiftRange.upperBound...])
        } else {
            Text(text)
        }
    }
}
