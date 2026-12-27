import Foundation

/// The stages an agent-assisted delivery task moves through.
enum TaskStage: String, Codable, CaseIterable, Sendable {
    case spec = "Spec"
    case build = "Build"
    case verify = "Verify"
    case review = "Review"
    case done = "Done"

    /// The next stage in the pipeline, or `nil` when the task is done.
    var next: TaskStage? {
        let stages = Self.allCases
        guard let index = stages.firstIndex(of: self), index + 1 < stages.count else {
            return nil
        }
        return stages[index + 1]
    }

    var order: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}
