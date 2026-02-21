import UIKit
import SwiftUI

struct DeviceInfo {
    static var isIPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    static var isIPhone: Bool {
        UIDevice.current.userInterfaceIdiom == .phone
    }

    static var screenWidth: CGFloat {
        UIScreen.main.bounds.width
    }

    static var screenHeight: CGFloat {
        UIScreen.main.bounds.height
    }

    static var isSmallScreen: Bool {
        screenWidth < 375
    }

    static var hasNotch: Bool {
        guard let windowScene = UIApplication.shared.connectedScenes
            .first as? UIWindowScene,
              let window = windowScene.windows.first else { return false }
        return window.safeAreaInsets.top > 20
    }

    // Returns a scale factor for font/UI sizing based on device
    static var uiScaleFactor: CGFloat {
        if isIPad { return 1.3 }
        if isSmallScreen { return 0.9 }
        return 1.0
    }

    // Column count for grid layouts
    static func gridColumns(compact: Bool) -> Int {
        if compact { return 2 }
        if isIPad { return 4 }
        return 2
    }

    // Canvas size for tracing/drawing (as fraction of screen width)
    static func canvasSize(availableWidth: CGFloat) -> CGFloat {
        if isIPad { return availableWidth * 0.55 }
        return availableWidth * 0.92
    }
}
