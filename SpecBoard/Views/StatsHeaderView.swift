import SwiftUI

struct StatsHeaderView: View {
    @ObservedObject var store: TaskStore

    private var progressPercent: Int {
        Int((store.progress * 100).rounded())
    }

    private var summaryText: String {
        guard !store.tasks.isEmpty else { return "No tasks yet" }
        return "\(store.completedCount) of \(store.tasks.count) delivered"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("AGENTIC SDLC PIPELINE")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .tracking(0.8)
                    Text(summaryText)
                        .font(.title2.weight(.bold))
                        .contentTransition(.numericText())
                    Text("Spec → Build → Verify → Review → Done")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                ZStack {
                    Circle()
                        .stroke(Color.accentColor.opacity(0.15), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: store.progress > 0 ? max(0.03, store.progress) : 0)
                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.snappy, value: store.progress)
                    Text("\(progressPercent)%")
                        .font(.caption.weight(.bold).monospacedDigit())
                }
                .frame(width: 58, height: 58)
                .accessibilityElement(children: .ignore)
                .accessibilityIdentifier("progressRing")
                .accessibilityLabel("Delivery progress")
                .accessibilityValue("\(progressPercent) percent")
            }

            HStack(spacing: 4) {
                ForEach(TaskStage.allCases, id: \.self) { stage in
                    HStack(spacing: 3) {
                        Image(systemName: stage.iconName)
                            .font(.system(size: 9, weight: .semibold))
                        Text(stage.rawValue)
                            .font(.system(size: 10, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(stage.tint.opacity(0.12), in: Capsule())
                    .foregroundStyle(stage.tint)
                }
            }
        }
        .padding(18)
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

#Preview {
    StatsHeaderView(store: TaskStore(persister: InMemoryTaskStore(), seedIfEmpty: true))
        .padding()
        .background(Color(.systemGroupedBackground))
}
