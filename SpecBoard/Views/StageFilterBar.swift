import SwiftUI

struct StageFilterBar: View {
    @ObservedObject var store: TaskStore
    @Binding var selectedStage: TaskStage?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                filterButton(title: "All", stage: nil, identifier: "filter-All")
                ForEach(TaskStage.allCases, id: \.self) { stage in
                    filterButton(
                        title: stage.rawValue,
                        stage: stage,
                        identifier: "filter-\(stage.rawValue)"
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 2)
        }
        .accessibilityIdentifier("stageFilterBar")
    }

    private func filterButton(title: String, stage: TaskStage?, identifier: String) -> some View {
        let isSelected = selectedStage == stage
        let count = store.count(for: stage)

        return Button {
            selectedStage = stage
        } label: {
            HStack(spacing: 4) {
                Text(title)
                Text("\(count)")
                    .font(.caption2.weight(.bold).monospacedDigit())
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(
                        isSelected ? Color.white.opacity(0.22) : Color.primary.opacity(0.08),
                        in: Capsule()
                    )
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .background(
                isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.primary.opacity(isSelected ? 0 : 0.08))
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel("\(title), \(count) \(count == 1 ? "task" : "tasks")")
    }
}

struct FilteredEmptyStateView: View {
    let stage: TaskStage?
    var onShowAll: () -> Void

    private var stageTitle: String {
        stage?.rawValue ?? "this stage"
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(.tint)
                .frame(width: 60, height: 60)
                .background(
                    Color.accentColor.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )

            Text("No tasks in \(stageTitle)")
                .font(.headline)
                .accessibilityIdentifier("filteredEmptyState")

            Text("No tasks are currently in the \(stageTitle) stage.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Show all tasks", action: onShowAll)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("showAllTasksButton")
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 24)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06))
        )
    }
}

#Preview("Filter bar") {
    StageFilterBar(
        store: TaskStore(persister: InMemoryTaskStore(), seedIfEmpty: true),
        selectedStage: .constant(.review)
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Filtered empty") {
    FilteredEmptyStateView(stage: .review) {}
        .padding()
        .background(Color(.systemGroupedBackground))
}
