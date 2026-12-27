import Foundation

/// Persistence boundary for delivery tasks.
protocol TaskPersisting {
    func load() -> [DeliveryTask]?
    func save(_ tasks: [DeliveryTask])
}

/// Production persistence backed by `UserDefaults` (JSON encoded).
final class UserDefaultsTaskStore: TaskPersisting {
    static let defaultKey = "specboard.tasks.v1"

    private let defaults: UserDefaults
    private let key: String
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(defaults: UserDefaults = .standard, key: String = UserDefaultsTaskStore.defaultKey) {
        self.defaults = defaults
        self.key = key
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
    }

    func load() -> [DeliveryTask]? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode([DeliveryTask].self, from: data)
    }

    func save(_ tasks: [DeliveryTask]) {
        guard let data = try? encoder.encode(tasks) else { return }
        defaults.set(data, forKey: key)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}

/// In-memory store for previews and tests.
final class InMemoryTaskStore: TaskPersisting {
    var tasks: [DeliveryTask]?

    init(tasks: [DeliveryTask]? = nil) {
        self.tasks = tasks
    }

    func load() -> [DeliveryTask]? {
        tasks
    }

    func save(_ tasks: [DeliveryTask]) {
        self.tasks = tasks
    }
}
