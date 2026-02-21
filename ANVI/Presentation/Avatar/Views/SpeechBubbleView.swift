import SwiftUI

struct SpeechBubbleView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppTheme.Typography.body(15))
            .foregroundColor(AppTheme.Colors.textPrimary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md)
                        .fill(Color.white)
                        .anviShadow(AppTheme.Shadow.medium)

                    // Tail pointing down
                    Triangle()
                        .fill(Color.white)
                        .frame(width: 16, height: 10)
                        .offset(y: 9)
                }
            )
            .frame(maxWidth: 260)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
