import SwiftUI

struct GradientBackground: View {
    let gradient: LinearGradient

    init(_ gradient: LinearGradient = AppTheme.Colors.backgroundGradient) {
        self.gradient = gradient
    }

    var body: some View {
        gradient
            .ignoresSafeArea()
    }
}

struct ModuleGradientBackground: View {
    let module: String

    var gradient: LinearGradient {
        switch module {
        case AppConstants.Module.read: AppTheme.Colors.readGradient
        case AppConstants.Module.write: AppTheme.Colors.writeGradient
        case AppConstants.Module.draw: AppTheme.Colors.drawGradient
        default: AppTheme.Colors.primaryGradient
        }
    }

    var body: some View {
        gradient.ignoresSafeArea()
    }
}
