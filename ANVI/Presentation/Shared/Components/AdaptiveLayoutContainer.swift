import SwiftUI

struct LayoutContext {
    let isCompact: Bool
    let isIPad: Bool
    let size: CGSize
    let columns: Int

    var canvasSize: CGFloat {
        isIPad ? size.width * 0.55 : size.width * 0.92
    }

    var avatarScale: CGFloat { isIPad ? 1.4 : 1.0 }
    var fontScale: CGFloat { isIPad ? 1.2 : 1.0 }
    var horizontalPadding: CGFloat { isIPad ? 48 : 20 }
    var gridSpacing: CGFloat { isIPad ? 24 : 16 }

    var isLandscape: Bool { size.width > size.height }
    var canShowSideBySide: Bool { isIPad && size.width > 700 }
}

struct AdaptiveLayoutContainer<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var hSizeClass
    let content: (LayoutContext) -> Content

    var body: some View {
        GeometryReader { proxy in
            content(LayoutContext(
                isCompact: hSizeClass == .compact,
                isIPad: UIDevice.current.userInterfaceIdiom == .pad,
                size: proxy.size,
                columns: columnCount(proxy.size.width)
            ))
        }
    }

    private func columnCount(_ width: CGFloat) -> Int {
        switch width {
        case ..<480: return 2
        case 480..<768: return 3
        default: return 4
        }
    }
}
