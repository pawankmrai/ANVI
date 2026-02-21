import SwiftUI

struct ObjectRecognitionResultView: View {
    @Environment(AppRouter.self) private var router
    let label: String
    let confidence: Double

    @State private var showConfetti = false
    @State private var animateIn = false
    @State private var starsEarned: Int

    init(label: String, confidence: Double) {
        self.label = label
        self.confidence = confidence
        self._starsEarned = State(initialValue: confidence > 0.8 ? 3 : (confidence > 0.6 ? 2 : 1))
    }

    var isGoodResult: Bool { confidence > 0.6 }

    var resultMessage: String {
        if confidence > 0.85 {
            return "Excellent! That's clearly a \(label)!"
        } else if confidence > 0.7 {
            return "Great job! It looks like a \(label)!"
        } else if confidence > 0.55 {
            return "I can see a \(label) in there!"
        } else {
            return "Keep practicing! Try drawing a \(label) again."
        }
    }

    var emojiForLabel: String {
        let emojiMap: [String: String] = [
            "circle": "⭕", "triangle": "🔺", "square": "🟦",
            "rectangle": "🟩", "star": "⭐",
            "cat": "🐱", "dog": "🐶", "house": "🏠",
            "sun": "☀️", "tree": "🌳", "fish": "🐟",
            "bird": "🐦", "flower": "🌸"
        ]
        return emojiMap[label.lowercased()] ?? "🎨"
    }

    var body: some View {
        ZStack {
            GradientBackground()

            if showConfetti && isGoodResult {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                // Emoji display
                Text(emojiForLabel)
                    .font(.system(size: 96))
                    .scaleEffect(animateIn ? 1.0 : 0.3)
                    .opacity(animateIn ? 1.0 : 0.0)

                // Result label
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text(label.capitalized)
                        .font(AppTheme.Typography.display(48))
                        .foregroundColor(AppTheme.Colors.drawModule)

                    // Confidence bar
                    VStack(spacing: AppTheme.Spacing.xs) {
                        HStack {
                            Text("Confidence")
                                .font(AppTheme.Typography.body(13))
                                .foregroundColor(AppTheme.Colors.textSecondary)
                            Spacer()
                            Text("\(Int(confidence * 100))%")
                                .font(AppTheme.Typography.body(13, weight: .bold))
                                .foregroundColor(AppTheme.Colors.drawModule)
                        }
                        ProgressBarView(
                            value: confidence * 100,
                            total: 100,
                            color: AppTheme.Colors.drawModule
                        )
                    }
                    .padding(.horizontal, AppTheme.Spacing.xxxl)
                }
                .opacity(animateIn ? 1.0 : 0.0)

                // Message
                Text(resultMessage)
                    .font(AppTheme.Typography.body(18, weight: .medium))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .opacity(animateIn ? 1.0 : 0.0)

                // Stars
                StarRatingView(stars: starsEarned, maxStars: 3, size: 40)
                    .opacity(animateIn ? 1.0 : 0.0)

                Spacer()

                // Buttons
                VStack(spacing: AppTheme.Spacing.sm) {
                    ANVIButton(
                        "Try Again",
                        icon: "arrow.counterclockwise",
                        style: .secondary
                    ) {
                        router.pop()
                    }

                    ANVIButton("Back to Draw", style: .ghost) {
                        router.popToRoot()
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxxl)
                .opacity(animateIn ? 1.0 : 0.0)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(AppAnimations.bouncy.delay(0.1)) {
                animateIn = true
            }
            if isGoodResult {
                withAnimation(.easeIn(duration: 0.3).delay(0.4)) {
                    showConfetti = true
                }
                HapticManager.shared.lessonComplete()
            }
        }
    }
}
