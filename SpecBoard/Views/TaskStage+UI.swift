import SwiftUI

extension TaskStage {
    var iconName: String {
        switch self {
        case .spec: "doc.text.fill"
        case .build: "hammer.fill"
        case .verify: "checkmark.shield.fill"
        case .review: "eye.fill"
        case .done: "checkmark.seal.fill"
        }
    }

    var tint: Color {
        switch self {
        case .spec: .indigo
        case .build: .orange
        case .verify: .teal
        case .review: .purple
        case .done: .green
        }
    }

    var nextActionTitle: String? {
        guard let next else { return nil }
        return "Advance to \(next.rawValue)"
    }
}
