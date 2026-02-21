import SwiftUI

struct PronunciationFeedbackView: View {
    @State var viewModel: PronunciationFeedbackViewModel

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: AppTheme.Spacing.xl) {
                // Target word
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("Say this word:")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)

                    Text(viewModel.expectedWord)
                        .font(AppTheme.Typography.lesson())
                        .foregroundColor(AppTheme.Colors.readModule)
                }
                .padding(.top, AppTheme.Spacing.xxxl)

                // Microphone
                ZStack {
                    Circle()
                        .fill(viewModel.isListening
                              ? AppTheme.Colors.readModule.opacity(0.15)
                              : AppTheme.Colors.backgroundSecondary)
                        .frame(width: 120, height: 120)

                    Image(systemName: viewModel.isListening ? AppIcons.microphone : AppIcons.microphoneOff)
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundColor(viewModel.isListening ? AppTheme.Colors.readModule : AppTheme.Colors.textSecondary)
                }
                .pulseEffect(isActive: viewModel.isListening)
                .onTapGesture {
                    if viewModel.isListening {
                        viewModel.stopListening()
                    } else {
                        viewModel.startListening()
                    }
                }

                Text(viewModel.isListening ? "Tap to stop" : "Tap to speak")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)

                // Transcript & score
                if !viewModel.transcript.isEmpty {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Text("You said: \"\(viewModel.transcript)\"")
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.textPrimary)
                            .multilineTextAlignment(.center)

                        Text(viewModel.scoreLabel)
                            .font(AppTheme.Typography.heading(28))
                            .foregroundColor(viewModel.scoreColor)

                        ProgressBarView(
                            value: viewModel.pronunciationScore,
                            color: viewModel.scoreColor,
                            height: 12,
                            showLabel: true
                        )
                        .frame(maxWidth: 200)
                    }
                    .padding(AppTheme.Spacing.lg)
                    .cardStyle()
                    .padding(.horizontal, AppTheme.Spacing.xl)
                }

                Spacer()
            }
        }
        .navigationTitle("Pronunciation Practice")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.requestAuthorization()
        }
    }
}
