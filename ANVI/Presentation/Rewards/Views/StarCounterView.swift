import SwiftUI

struct StarCounterView: View {
    let stars: Int
    let size: CGFloat
    var showLabel: Bool = true
    var animated: Bool = false

    @State private var scale: CGFloat = 1.0
    @State private var displayed: Int = 0

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: AppIcons.starFilled)
                .font(.system(size: size, weight: .bold))
                .foregroundColor(AppTheme.Colors.star)
                .scaleEffect(scale)

            if showLabel {
                Text("\(displayed)")
                    .font(AppTheme.Typography.body(size * 1.1, weight: .bold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3), value: displayed)
            }
        }
        .onAppear {
            if animated {
                animateToValue()
            } else {
                displayed = stars
            }
        }
        .onChange(of: stars) { _, newVal in
            if animated {
                animateIncrement(to: newVal)
            } else {
                displayed = newVal
            }
        }
    }

    private func animateToValue() {
        var current = 0
        let target = stars
        let step = max(1, target / 20)
        let timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            current = min(current + step, target)
            displayed = current
            if current >= target {
                timer.invalidate()
                withAnimation(AppAnimations.bouncy) {
                    scale = 1.2
                }
                withAnimation(AppAnimations.bouncy.delay(0.15)) {
                    scale = 1.0
                }
            }
        }
        timer.fire()
    }

    private func animateIncrement(to newVal: Int) {
        withAnimation(AppAnimations.bouncy) {
            scale = 1.3
            displayed = newVal
        }
        withAnimation(AppAnimations.bouncy.delay(0.2)) {
            scale = 1.0
        }
    }
}

// MARK: - Inline star badge for use in headers
struct StarBadge: View {
    let stars: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 3 : 5) {
            Image(systemName: AppIcons.starFilled)
                .font(.system(size: compact ? 12 : 16, weight: .bold))
                .foregroundColor(AppTheme.Colors.star)

            Text("\(stars)")
                .font(AppTheme.Typography.body(compact ? 12 : 16, weight: .bold))
                .foregroundColor(AppTheme.Colors.textPrimary)
        }
        .padding(.horizontal, compact ? AppTheme.Spacing.sm : AppTheme.Spacing.md)
        .padding(.vertical, compact ? 4 : AppTheme.Spacing.sm)
        .background(AppTheme.Colors.star.opacity(0.12))
        .clipShape(Capsule())
    }
}
