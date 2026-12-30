import SwiftUI

struct EditTaskView: View {
    @ObservedObject var store: TaskStore
    let task: DeliveryTask
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var acceptanceCriterion: String
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case title
        case acceptance
    }

    init(store: TaskStore, task: DeliveryTask) {
        self.store = store
        self.task = task
        _title = State(initialValue: task.title)
        _acceptanceCriterion = State(initialValue: task.acceptanceCriterion)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !acceptanceCriterion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Task title", text: $title)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .acceptance }
                        .accessibilityIdentifier("editTitleField")
                } header: {
                    Text("Task")
                } footer: {
                    Text("The task stays in \(task.stage.rawValue); editing does not change its stage.")
                }

                Section {
                    TextField("Acceptance criterion", text: $acceptanceCriterion)
                        .focused($focusedField, equals: .acceptance)
                        .submitLabel(.done)
                        .accessibilityIdentifier("editAcceptanceField")
                } header: {
                    Text("Definition of done")
                } footer: {
                    Text("What must be true for the task to be done?")
                }
            }
            .navigationTitle("Edit task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                EditTaskFormToolbar(
                    canSave: canSave,
                    onCancel: { dismiss() },
                    onSave: {
                        if store.updateTask(id: task.id, title: title, acceptanceCriterion: acceptanceCriterion) != nil {
                            dismiss()
                        }
                    }
                )
            }
        }
    }
}

private struct EditTaskFormToolbar: ToolbarContent {
    let canSave: Bool
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel", action: onCancel)
                .accessibilityIdentifier("cancelEditButton")
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Save", action: onSave)
                .disabled(!canSave)
                .accessibilityIdentifier("saveEditButton")
        }
    }
}

#Preview {
    EditTaskView(
        store: TaskStore(persister: InMemoryTaskStore(), seedIfEmpty: true),
        task: TaskStore.sampleTasks(now: Date())[0]
    )
}
