import SwiftUI

struct StarRatingView: View {
    let earned: Int
    let total: Int
    let size: CGFloat

    init(earned: Int, total: Int = 3, size: CGFloat = 36) {
        self.earned = earned
        self.total = total
        self.size = size
    }

    var body: some View {
        HStack(spacing: size * 0.15) {
            ForEach(0..<total, id: \.self) { i in
                Image(systemName: i < earned ? AppIcons.star : AppIcons.starOutline)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .foregroundColor(i < earned ? AppTheme.Colors.star : AppTheme.Colors.textSecondary.opacity(0.3))
                    .animation(
                        AppAnimations.bouncy.delay(Double(i) * 0.15),
                        value: earned
                    )
            }
        }
    }
}

struct AnimatedStarView: View {
    let filled: Bool
    let size: CGFloat
    @State private var scale: CGFloat = 1

    var body: some View {
        Image(systemName: filled ? AppIcons.star : AppIcons.starOutline)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundColor(filled ? AppTheme.Colors.star : AppTheme.Colors.textSecondary.opacity(0.3))
            .scaleEffect(scale)
            .onChange(of: filled) { _, newValue in
                if newValue {
                    withAnimation(AppAnimations.wobbly) {
                        scale = 1.4
                    }
                    withAnimation(AppAnimations.bouncy.delay(0.2)) {
                        scale = 1.0
                    }
                }
            }
    }
}
