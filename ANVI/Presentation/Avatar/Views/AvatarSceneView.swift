import SwiftUI

/// Main avatar display — uses Lottie for animations.
/// Lottie (via SPM: github.com/airbnb/lottie-spm) must be added to the project.
/// For MVP preview without Lottie, falls back to SF Symbol animated avatar.
struct AvatarSceneView: View {
    @Bindable var viewModel: AvatarViewModel
    let size: CGFloat

    var body: some View {
        ZStack {
            avatarBody
            if !viewModel.dialog.isEmpty {
                SpeechBubbleView(text: viewModel.dialog)
                    .offset(y: -size * 0.65)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(AppAnimations.standard, value: viewModel.dialog)
    }

    @ViewBuilder
    private var avatarBody: some View {
        // Placeholder avatar (SF Symbol based) until Lottie files are added
        ZStack {
            Circle()
                .fill(avatarBackground)
                .frame(width: size, height: size)
                .anviShadow(AppTheme.Shadow.large)

            VStack(spacing: size * 0.05) {
                // Eyes
                HStack(spacing: size * 0.15) {
                    eyeView
                    eyeView
                }

                // Mouth
                mouthView
            }
            .padding(.top, size * 0.1)

            // Listening indicator
            if viewModel.expression == .listening {
                Circle()
                    .stroke(AppTheme.Colors.secondary, lineWidth: 3)
                    .frame(width: size + 12, height: size + 12)
                    .pulseEffect(isActive: true)
            }
        }
    }

    private var avatarBackground: LinearGradient {
        switch viewModel.expression {
        case .happy, .celebrating:
            LinearGradient(colors: [Color(hex: "#FFE66D"), Color(hex: "#FF9A6C")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        case .thinking:
            LinearGradient(colors: [Color(hex: "#A29BFE"), Color(hex: "#6C5CE7")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        case .encouraging:
            LinearGradient(colors: [Color(hex: "#55EFC4"), Color(hex: "#00B894")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        case .listening:
            LinearGradient(colors: [Color(hex: "#74B9FF"), Color(hex: "#0984E3")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            AppTheme.Colors.primaryGradient
        }
    }

    private var eyeSize: CGFloat { size * 0.12 }

    private var eyeView: some View {
        ZStack {
            Circle()
                .fill(.white)
                .frame(width: eyeSize, height: eyeSize)
            Circle()
                .fill(Color(hex: "#2D3436"))
                .frame(width: eyeSize * 0.55, height: eyeSize * 0.55)
                .offset(
                    x: viewModel.expression == .thinking ? eyeSize * 0.1 : 0,
                    y: viewModel.isLipSyncing ? 0 : 0
                )
        }
        .scaleEffect(viewModel.expression == .happy || viewModel.expression == .celebrating ? 1.15 : 1.0)
        .animation(AppAnimations.bouncy, value: viewModel.expression)
    }

    private var mouthView: some View {
        Group {
            switch viewModel.expression {
            case .happy, .celebrating:
                Image(systemName: "mouth.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.3, height: size * 0.15)
                    .foregroundColor(Color(hex: "#2D3436"))
                    .scaleEffect(viewModel.expression == .celebrating ? 1.2 : 1.0)
            case .thinking:
                Capsule()
                    .fill(Color(hex: "#2D3436"))
                    .frame(width: size * 0.18, height: size * 0.05)
                    .offset(x: size * 0.04)
            case .encouraging:
                RoundedRectangle(cornerRadius: size * 0.04)
                    .fill(Color(hex: "#2D3436"))
                    .frame(width: size * 0.25, height: size * 0.07)
            default:
                Capsule()
                    .fill(Color(hex: "#2D3436"))
                    .frame(width: size * 0.22, height: viewModel.isLipSyncing ? size * 0.1 : size * 0.05)
                    .animation(AppAnimations.bouncy, value: viewModel.isLipSyncing)
            }
        }
        .animation(AppAnimations.standard, value: viewModel.expression)
    }
}

struct AvatarExpressionOverlay: View {
    let expression: AvatarExpression

    var body: some View {
        if expression == .celebrating {
            ZStack {
                ForEach(0..<5, id: \.self) { i in
                    Image(systemName: AppIcons.star)
                        .foregroundColor(AppTheme.Colors.star)
                        .font(.system(size: CGFloat.random(in: 12...22)))
                        .offset(
                            x: CGFloat.random(in: -40...40),
                            y: CGFloat.random(in: -40...(-10))
                        )
                        .opacity(0.9)
                }
            }
        }
    }
}
