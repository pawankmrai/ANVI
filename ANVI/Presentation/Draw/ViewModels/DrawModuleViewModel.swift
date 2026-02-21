import Foundation
import Observation

@Observable
@MainActor
final class DrawModuleViewModel {
    var drawingTasks: [DrawingTask] = []
    var isLoading = false

    private let fetchTasksUseCase: FetchDrawingTasksUseCase
    private let ageGroup: String

    init(fetchTasksUseCase: FetchDrawingTasksUseCase, ageGroup: String) {
        self.fetchTasksUseCase = fetchTasksUseCase
        self.ageGroup = ageGroup
    }

    func onAppear() {
        Task { await loadTasks() }
    }

    private func loadTasks() async {
        isLoading = true
        drawingTasks = (try? await fetchTasksUseCase.execute(ageGroup: ageGroup)) ?? []
        isLoading = false
    }
}
