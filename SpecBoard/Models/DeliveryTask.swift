import Foundation

/// A single unit of work tracked by SpecBoard.
struct DeliveryTask: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var title: String
    var acceptanceCriterion: String
    var stage: TaskStage
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        acceptanceCriterion: String,
        stage: TaskStage = .spec,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.acceptanceCriterion = acceptanceCriterion
        self.stage = stage
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
