import SwiftUI
import SwiftData

@main
struct ANVIApp: App {
    @State private var router = AppRouter()
    @State private var coordinator = NavigationCoordinator()

    var body: some Scene {
        WindowGroup {
            RootNavigationView(
                coordinator: coordinator,
                router: router
            )
            .modelContainer(ServiceContainer.shared.modelContainer)
            .environment(router)
            .environment(coordinator)
        }
    }
}
