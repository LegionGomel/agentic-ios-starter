import XCTest
@testable import SpecBoard

// swiftlint:disable:next type_body_length
@MainActor final class TaskStoreTests: XCTestCase {
    private let fixedNow = Date(timeIntervalSince1970: 1_800_000_000)

    private func makeStore(
        tasks: [DeliveryTask]? = nil,
        seedIfEmpty: Bool = false,
        now: @escaping () -> Date = { Date(timeIntervalSince1970: 1_800_000_000) }
    ) -> (store: TaskStore, persister: InMemoryTaskStore) {
        let persister = InMemoryTaskStore(tasks: tasks)
        let store = TaskStore(persister: persister, seedIfEmpty: seedIfEmpty, dateProvider: now)
        return (store, persister)
    }

    private func advanceToDone(_ store: TaskStore, task: DeliveryTask) {
        var current: DeliveryTask? = task
        while let next = current, next.stage != .done {
            current = store.advance(next)
        }
    }

    // MARK: - Seeding

    func testSeedsSampleTasksWhenThereIsNoSavedState() {
        let store = TaskStore(
            persister: InMemoryTaskStore(),
            seedIfEmpty: true,
            dateProvider: { self.fixedNow }
        )

        XCTAssertEqual(store.tasks.count, 5)
        XCTAssertEqual(store.completedCount, 1)
        XCTAssertEqual(store.tasks.map(\.stage), [.done, .review, .verify, .build, .spec])
    }

    func testDoesNotReseedWhenSavedStateIsEmpty() {
        let store = TaskStore(persister: InMemoryTaskStore(tasks: []), seedIfEmpty: true)

        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertEqual(store.progress, 0)
    }

    func testLoadsSavedTasksInsteadOfSeeding() {
        let saved = [
            DeliveryTask(title: "Saved task", acceptanceCriterion: "It survives", stage: .verify)
        ]
        let store = TaskStore(persister: InMemoryTaskStore(tasks: saved), seedIfEmpty: true)

        XCTAssertEqual(store.tasks, saved)
    }

    // MARK: - Adding

    func testAddTaskTrimsWhitespaceAndStartsInSpec() {
        let (store, persister) = makeStore(now: { self.fixedNow })

        let task = store.addTask(title: "  Ship demo \n", acceptanceCriterion: " Tests pass ")

        XCTAssertEqual(task?.title, "Ship demo")
        XCTAssertEqual(task?.acceptanceCriterion, "Tests pass")
        XCTAssertEqual(task?.stage, .spec)
        XCTAssertEqual(task?.createdAt, fixedNow)
        XCTAssertEqual(task?.updatedAt, fixedNow)
        XCTAssertEqual(store.tasks.first?.id, task?.id)
        XCTAssertEqual(persister.tasks?.count, 1)
    }

    func testAddTaskRejectsBlankInput() {
        let (store, persister) = makeStore()

        XCTAssertNil(store.addTask(title: "   \n", acceptanceCriterion: "Criterion"))
        XCTAssertNil(store.addTask(title: "Title", acceptanceCriterion: "  "))
        XCTAssertNil(store.addTask(title: "", acceptanceCriterion: ""))
        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertNil(persister.tasks)
    }

    // MARK: - Advancing

    func testAdvanceMovesThroughEveryStageInOrder() {
        let (store, _) = makeStore()
        guard let task = store.addTask(title: "Pipeline", acceptanceCriterion: "Moves stage by stage") else {
            return XCTFail("Expected a task to be added")
        }

        var current = task
        for expectedStage in [TaskStage.build, .verify, .review, .done] {
            guard let updated = store.advance(current) else {
                return XCTFail("Expected advance to \(expectedStage)")
            }
            XCTAssertEqual(updated.stage, expectedStage)
            current = updated
        }

        XCTAssertNil(store.advance(current), "Done is a terminal stage")
        XCTAssertEqual(store.tasks.first?.stage, .done)
    }

    func testAdvanceUpdatesTimestampUsingDateProvider() {
        var now = fixedNow
        let (store, _) = makeStore(now: { now })
        guard let task = store.addTask(title: "Timestamps", acceptanceCriterion: "Updated on advance") else {
            return XCTFail("Expected a task to be added")
        }

        now = fixedNow.addingTimeInterval(600)
        let updated = store.advance(task)

        XCTAssertEqual(updated?.updatedAt, now)
        XCTAssertEqual(updated?.createdAt, fixedNow)
    }

    func testAdvanceUnknownTaskReturnsNil() {
        let (store, _) = makeStore()
        let stranger = DeliveryTask(title: "Stranger", acceptanceCriterion: "Not in store")

        XCTAssertNil(store.advance(stranger))
    }

    // MARK: - Deleting

    func testDeleteRemovesTaskAndPersists() {
        let (store, persister) = makeStore()
        guard
            let first = store.addTask(title: "First", acceptanceCriterion: "Criterion A"),
            let second = store.addTask(title: "Second", acceptanceCriterion: "Criterion B")
        else {
            return XCTFail("Expected both tasks to be added")
        }

        store.delete(first)

        XCTAssertEqual(store.tasks.map(\.id), [second.id])
        XCTAssertEqual(persister.tasks?.map(\.id), [second.id])
    }

    // MARK: - Progress

    func testProgressAndCounts() {
        let (store, _) = makeStore()
        let tasks = (0..<4).compactMap { index in
            store.addTask(title: "Task \(index)", acceptanceCriterion: "Criterion \(index)")
        }

        advanceToDone(store, task: tasks[0])
        advanceToDone(store, task: tasks[1])

        XCTAssertEqual(store.completedCount, 2)
        XCTAssertEqual(store.activeCount, 2)
        XCTAssertEqual(store.progress, 0.5, accuracy: 0.0001)
    }

    func testSampleTasksHaveValidCriteria() {
        let samples = TaskStore.sampleTasks(now: fixedNow)

        XCTAssertFalse(samples.isEmpty)
        XCTAssertTrue(samples.allSatisfy { !$0.title.isEmpty && !$0.acceptanceCriterion.isEmpty })
        XCTAssertEqual(samples.map(\.stage), [.done, .review, .verify, .build, .spec])
    }

    // MARK: - Persistence

    func testDeliveryTaskCodableRoundTrip() throws {
        let task = DeliveryTask(
            id: UUID(uuidString: "11111111-2222-3333-4444-555555555555")!,
            title: "Codable",
            acceptanceCriterion: "Round-trips",
            stage: .review,
            createdAt: fixedNow,
            updatedAt: fixedNow.addingTimeInterval(60)
        )

        let data = try JSONEncoder().encode(task)
        let decoded = try JSONDecoder().decode(DeliveryTask.self, from: data)

        XCTAssertEqual(decoded, task)
    }

    func testUserDefaultsStoreRoundTripAndClear() {
        let suiteName = "TaskStoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = UserDefaultsTaskStore(defaults: defaults, key: "tasks")
        XCTAssertNil(store.load())

        let tasks = [DeliveryTask(title: "Persisted", acceptanceCriterion: "Survives relaunch", stage: .verify)]
        store.save(tasks)
        XCTAssertEqual(store.load(), tasks)

        store.clear()
        XCTAssertNil(store.load())
    }

    func testSavedStateIsReloadedByANewStore() {
        let persister = InMemoryTaskStore()
        let first = TaskStore(persister: persister, seedIfEmpty: false, dateProvider: { self.fixedNow })
        first.addTask(title: "Persist me", acceptanceCriterion: "Visible after relaunch")

        let second = TaskStore(persister: persister, seedIfEmpty: true)

        XCTAssertEqual(second.tasks.map(\.title), ["Persist me"])
    }

    // MARK: - Filtering

    func testCountsAndFilteringForSampleTasks() {
        let store = TaskStore(
            persister: InMemoryTaskStore(),
            seedIfEmpty: true,
            dateProvider: { self.fixedNow }
        )

        XCTAssertEqual(store.count(for: nil), 5)
        XCTAssertEqual(store.tasks(in: nil), store.tasks)

        for stage in TaskStage.allCases {
            XCTAssertEqual(store.count(for: stage), 1, "Expected one sample task in \(stage)")
            XCTAssertTrue(store.tasks(in: stage).allSatisfy { $0.stage == stage })
        }
    }

    func testTasksInStageIsEmptyWhenNoTasksMatch() {
        let (store, _) = makeStore()

        XCTAssertTrue(store.tasks(in: .done).isEmpty)
        XCTAssertEqual(store.count(for: nil), 0)
        XCTAssertEqual(store.count(for: .spec), 0)
    }

    func testFilteringAndCountsUpdateAfterAddAdvanceAndDelete() {
        let (store, _) = makeStore()
        guard
            let first = store.addTask(title: "Spec task", acceptanceCriterion: "Stays in spec"),
            let second = store.addTask(title: "Build task", acceptanceCriterion: "Moves to build"),
            let third = store.addTask(title: "Deleted task", acceptanceCriterion: "Will be deleted")
        else {
            return XCTFail("Expected all tasks to be added")
        }

        store.advance(second)
        store.delete(third)

        XCTAssertEqual(store.count(for: nil), 2)
        XCTAssertEqual(store.count(for: .spec), 1)
        XCTAssertEqual(store.count(for: .build), 1)
        XCTAssertEqual(store.count(for: .verify), 0)
        XCTAssertEqual(store.tasks(in: .spec).map(\.id), [first.id])
        XCTAssertEqual(store.tasks(in: .build).map(\.id), [second.id])
        XCTAssertTrue(store.tasks(in: .review).isEmpty)
    }

    func testAdvancingLastTaskOutOfStageEmptiesThatStage() {
        let (store, _) = makeStore()
        guard let task = store.addTask(title: "Only spec task", acceptanceCriterion: "Moves to build") else {
            return XCTFail("Expected a task to be added")
        }

        XCTAssertEqual(store.count(for: .spec), 1)
        store.advance(task)

        XCTAssertEqual(store.count(for: .spec), 0)
        XCTAssertTrue(store.tasks(in: .spec).isEmpty)
        XCTAssertEqual(store.count(for: .build), 1)
        XCTAssertEqual(store.count(for: nil), 1)
    }

    // MARK: - Editing

    func testUpdateTaskTrimsWhitespaceAndKeepsImmutableFields() {
        var now = fixedNow
        let (store, persister) = makeStore(now: { now })
        guard let task = store.addTask(title: "Original title", acceptanceCriterion: "Original criterion") else {
            return XCTFail("Expected a task to be added")
        }
        guard let advanced = store.advance(task) else {
            return XCTFail("Expected the task to advance to Build")
        }

        now = fixedNow.addingTimeInterval(300)
        let updated = store.updateTask(
            id: advanced.id,
            title: "  Revised title \n",
            acceptanceCriterion: " Revised criterion "
        )

        XCTAssertEqual(updated?.id, task.id)
        XCTAssertEqual(updated?.title, "Revised title")
        XCTAssertEqual(updated?.acceptanceCriterion, "Revised criterion")
        XCTAssertEqual(updated?.stage, .build, "Stage must not change when editing")
        XCTAssertEqual(updated?.createdAt, fixedNow, "Creation date must not change when editing")
        XCTAssertEqual(updated?.updatedAt, fixedNow.addingTimeInterval(300))
        XCTAssertEqual(store.tasks.first, updated)
        XCTAssertEqual(persister.tasks?.first, updated)
    }

    func testUpdateTaskRejectsBlankFieldsAndUnknownID() {
        let (store, persister) = makeStore()
        guard
            let first = store.addTask(title: "First", acceptanceCriterion: "First criterion"),
            let second = store.addTask(title: "Second", acceptanceCriterion: "Second criterion")
        else {
            return XCTFail("Expected both tasks to be added")
        }
        let originalTasks = store.tasks

        XCTAssertNil(store.updateTask(id: first.id, title: "   ", acceptanceCriterion: "Valid criterion"))
        XCTAssertNil(store.updateTask(id: first.id, title: "Valid title", acceptanceCriterion: " \n "))
        XCTAssertNil(store.updateTask(id: first.id, title: "", acceptanceCriterion: ""))
        XCTAssertNil(store.updateTask(id: UUID(), title: "Valid title", acceptanceCriterion: "Valid criterion"))

        XCTAssertEqual(store.tasks, originalTasks, "Rejected edits must not change existing tasks")
        XCTAssertEqual(persister.tasks, originalTasks)
        XCTAssertEqual(store.tasks.first { $0.id == second.id }?.title, "Second")
    }

    func testUpdateTaskIsPersistedAndSurvivesReload() {
        let persister = InMemoryTaskStore()
        let first = TaskStore(persister: persister, seedIfEmpty: false, dateProvider: { self.fixedNow })
        guard let task = first.addTask(title: "Draft title", acceptanceCriterion: "Draft criterion") else {
            return XCTFail("Expected a task to be added")
        }

        let updated = first.updateTask(
            id: task.id,
            title: "Final title",
            acceptanceCriterion: "Final criterion"
        )

        XCTAssertEqual(updated?.title, "Final title")
        let reloaded = TaskStore(persister: persister, seedIfEmpty: true)
        XCTAssertEqual(reloaded.tasks.count, 1)
        XCTAssertEqual(reloaded.tasks.first?.title, "Final title")
        XCTAssertEqual(reloaded.tasks.first?.acceptanceCriterion, "Final criterion")
        XCTAssertEqual(reloaded.tasks.first?.stage, .spec)
    }
}
