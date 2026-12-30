import Combine
import Foundation

/// Observable state for the SpecBoard delivery pipeline.
@MainActor
final class TaskStore: ObservableObject {
    @Published private(set) var tasks: [DeliveryTask]

    private let persister: TaskPersisting
    private let dateProvider: () -> Date

    init(
        persister: TaskPersisting = UserDefaultsTaskStore(),
        seedIfEmpty: Bool = true,
        dateProvider: @escaping () -> Date = Date.init
    ) {
        self.persister = persister
        self.dateProvider = dateProvider

        if let saved = persister.load() {
            // A saved empty array means the user deleted every task: keep it empty.
            tasks = saved
        } else if seedIfEmpty {
            tasks = Self.sampleTasks(now: dateProvider())
            persister.save(tasks)
        } else {
            tasks = []
        }
    }

    var completedCount: Int {
        tasks.filter { $0.stage == .done }.count
    }

    var activeCount: Int {
        tasks.count - completedCount
    }

    /// Fraction of tasks in the Done stage, from 0 to 1.
    var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(completedCount) / Double(tasks.count)
    }

    /// Tasks in the given stage, or all tasks when `stage` is `nil` (All).
    func tasks(in stage: TaskStage?) -> [DeliveryTask] {
        guard let stage else { return tasks }
        return tasks.filter { $0.stage == stage }
    }

    /// Number of tasks in the given stage, or the total when `stage` is `nil` (All).
    func count(for stage: TaskStage?) -> Int {
        tasks(in: stage).count
    }

    /// Adds a task in the Spec stage. Returns `nil` when either field is blank.
    @discardableResult
    func addTask(title: String, acceptanceCriterion: String) -> DeliveryTask? {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanCriterion = acceptanceCriterion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !cleanCriterion.isEmpty else { return nil }

        let now = dateProvider()
        let task = DeliveryTask(
            title: cleanTitle,
            acceptanceCriterion: cleanCriterion,
            stage: .spec,
            createdAt: now,
            updatedAt: now
        )
        tasks.insert(task, at: 0)
        persist()
        return task
    }

    /// Moves a task to the next stage. Returns the updated task, or `nil` if it is already Done.
    @discardableResult
    func advance(_ task: DeliveryTask) -> DeliveryTask? {
        guard
            let index = tasks.firstIndex(where: { $0.id == task.id }),
            let nextStage = tasks[index].stage.next
        else {
            return nil
        }

        tasks[index].stage = nextStage
        tasks[index].updatedAt = dateProvider()
        let updated = tasks[index]
        persist()
        return updated
    }

    /// Updates the title and acceptance criterion of an existing task.
    /// Keeps `id`, `stage` and `createdAt`; updates `updatedAt` via `dateProvider`.
    /// Returns `nil` when either field is blank or the task id is unknown.
    @discardableResult
    func updateTask(id: UUID, title: String, acceptanceCriterion: String) -> DeliveryTask? {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanCriterion = acceptanceCriterion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard
            !cleanTitle.isEmpty,
            !cleanCriterion.isEmpty,
            let index = tasks.firstIndex(where: { $0.id == id })
        else {
            return nil
        }

        tasks[index].title = cleanTitle
        tasks[index].acceptanceCriterion = cleanCriterion
        tasks[index].updatedAt = dateProvider()
        let updated = tasks[index]
        persist()
        return updated
    }

    func delete(_ task: DeliveryTask) {
        tasks.removeAll { $0.id == task.id }
        persist()
    }

    private func persist() {
        persister.save(tasks)
    }

    /// Example tasks shipped with the demo so the pipeline is never empty on first launch.
    static func sampleTasks(now: Date) -> [DeliveryTask] {
        [
            DeliveryTask(
                title: "Add a task with title and acceptance criterion",
                acceptanceCriterion: "Blank titles are rejected; valid tasks appear instantly in Spec.",
                stage: .done,
                createdAt: now.addingTimeInterval(-86_400 * 5),
                updatedAt: now.addingTimeInterval(-86_400 * 4)
            ),
            DeliveryTask(
                title: "Persist tasks across app launches",
                acceptanceCriterion: "Relaunching keeps every task and its current stage.",
                stage: .review,
                createdAt: now.addingTimeInterval(-86_400 * 4),
                updatedAt: now.addingTimeInterval(-86_400)
            ),
            DeliveryTask(
                title: "Advance a task through the SDLC pipeline",
                acceptanceCriterion: "Spec → Build → Verify → Review → Done; no skipping stages.",
                stage: .verify,
                createdAt: now.addingTimeInterval(-86_400 * 3),
                updatedAt: now.addingTimeInterval(-86_400 / 2)
            ),
            DeliveryTask(
                title: "Delete a task with a swipe action",
                acceptanceCriterion: "Swipe left on a row, tap Delete, and the list updates.",
                stage: .build,
                createdAt: now.addingTimeInterval(-86_400 * 2),
                updatedAt: now.addingTimeInterval(-3_600)
            ),
            DeliveryTask(
                title: "Add an empty state with a clear call to action",
                acceptanceCriterion: "With zero tasks, the screen explains how to create the first one.",
                stage: .spec,
                createdAt: now.addingTimeInterval(-86_400),
                updatedAt: now.addingTimeInterval(-86_400)
            )
        ]
    }
}
