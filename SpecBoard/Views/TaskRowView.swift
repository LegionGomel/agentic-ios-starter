import SwiftUI

struct TaskRowView: View {
    let task: DeliveryTask
    var onAdvance: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: task.stage.iconName)
                    .font(.headline)
                    .foregroundStyle(task.stage.tint)
                    .frame(width: 36, height: 36)
                    .background(
                        task.stage.tint.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(task.acceptanceCriterion)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Text(task.stage.rawValue)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(task.stage.tint.opacity(0.14), in: Capsule())
                    .foregroundStyle(task.stage.tint)
                    .accessibilityIdentifier("stage-\(task.title)")
                    .accessibilityLabel(task.stage.rawValue)
            }

            if let nextTitle = task.stage.nextActionTitle {
                Button(action: onAdvance) {
                    Label(nextTitle, systemImage: "arrow.right.circle.fill")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(task.stage.tint)
                .accessibilityIdentifier("advance-\(task.title)")
            } else {
                Label("Completed", systemImage: "checkmark.seal.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.green)
                    .accessibilityIdentifier("completed-\(task.title)")
            }
        }
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.05))
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("taskRow-\(task.title)")
    }
}

#Preview {
    VStack {
        TaskRowView(task: TaskStore.sampleTasks(now: Date())[4]) {}
        TaskRowView(task: TaskStore.sampleTasks(now: Date())[0]) {}
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
