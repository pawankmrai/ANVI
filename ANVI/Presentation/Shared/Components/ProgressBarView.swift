import SwiftUI

struct ProgressBarView: View {
    let value: Double          // 0.0 – 1.0
    let color: Color
    let height: CGFloat
    var showLabel: Bool = false

    init(
        value: Double,
        color: Color = AppTheme.Colors.primary,
        height: CGFloat = 10,
        showLabel: Bool = false
    ) {
        self.value = value
        self.color = color
        self.height = height
        self.showLabel = showLabel
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            if showLabel {
                Text("\(Int(value * 100))%")
                    .font(AppTheme.Typography.label())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(color.opacity(0.15))
                        .frame(height: height)

                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(color)
                        .frame(width: geo.size.width * min(1, max(0, value)), height: height)
                        .animation(AppAnimations.gentle, value: value)
                }
            }
            .frame(height: height)
        }
    }
}
