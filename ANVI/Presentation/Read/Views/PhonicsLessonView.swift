import SwiftUI

struct PhonicsLessonView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: PhonicsLessonViewModel
    @State private var showCompletion = false

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: AppTheme.Spacing.xl) {
                // Progress
                ProgressBarView(
                    value: viewModel.progress,
                    color: AppTheme.Colors.readModule,
                    height: 8
                )
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.top)

                if let lesson = viewModel.currentLesson {
                    Spacer()

                    // Large letter display
                    VStack(spacing: AppTheme.Spacing.lg) {
                        ZStack {
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.xl)
                                .fill(AppTheme.Colors.readModule.opacity(0.1))
                                .frame(width: 200, height: 200)

                            Text(lesson.letter)
                                .font(AppTheme.Typography.phonics())
                                .foregroundColor(AppTheme.Colors.readModule)
                                .bounceEffect(trigger: !viewModel.isPlaying)
                        }

                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("Sounds like:")
                                .font(AppTheme.Typography.body())
                                .foregroundColor(AppTheme.Colors.textSecondary)

                            Text("\"\(lesson.phoneme)\"")
                                .font(AppTheme.Typography.heading(32))
                                .foregroundColor(AppTheme.Colors.readModule)

                            Text("As in: \(lesson.exampleWord)")
                                .font(AppTheme.Typography.subheading())
                                .foregroundColor(AppTheme.Colors.textPrimary)
                        }
                    }

                    // Play button
                    Button {
                        viewModel.playCurrentLetter()
                    } label: {
                        HStack(spacing: AppTheme.Spacing.sm) {
                            Image(systemName: viewModel.isPlaying ? AppIcons.waveform : AppIcons.play)
                                .font(.system(size: 20, weight: .bold))
                            Text(viewModel.isPlaying ? "Listening..." : "Hear it again")
                                .font(AppTheme.Typography.body(16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, AppTheme.Spacing.xl)
                        .padding(.vertical, AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.readModule)
                        .clipShape(Capsule())
                    }
                    .disabled(viewModel.isPlaying)
                    .buttonStyle(BounceButtonStyle(scale: 0.95))

                    Spacer()

                    // Next button
                    ANVIButton(
                        viewModel.isLastLesson ? "Finish! 🎉" : "Next Letter →",
                        style: .primary
                    ) {
                        if viewModel.isLastLesson {
                            showCompletion = true
                        } else {
                            viewModel.nextLesson()
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
        }
        .navigationTitle("Phonics")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.onAppear() }
        .navigationDestination(isPresented: $showCompletion) {
            ReadLessonCompletionView(stars: viewModel.starsEarned, module: "Phonics")
        }
    }
}
