import SwiftUI

struct AddTaskView: View {
    @ObservedObject var store: TaskStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var acceptanceCriterion = ""
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case title
        case acceptance
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !acceptanceCriterion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    @ToolbarContentBuilder
    private var formToolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
                .accessibilityIdentifier("cancelTaskButton")
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Add") {
                if store.addTask(title: title, acceptanceCriterion: acceptanceCriterion) != nil {
                    dismiss()
                }
            }
            .disabled(!canSave)
            .accessibilityIdentifier("saveTaskButton")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Task title", text: $title)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .acceptance }
                        .accessibilityIdentifier("titleField")
                } header: {
                    Text("Task")
                } footer: {
                    Text("Short, outcome-focused name, for example “Persist tasks across launches”.")
                }

                Section {
                    TextField("Acceptance criterion", text: $acceptanceCriterion)
                        .focused($focusedField, equals: .acceptance)
                        .submitLabel(.done)
                        .accessibilityIdentifier("acceptanceField")
                } header: {
                    Text("Definition of done")
                } footer: {
                    Text("What must be true for the task to move from Spec to Done?")
                }
            }
            .navigationTitle("New task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                formToolbar
            }
            .onAppear {
                focusedField = .title
            }
        }
    }
}

#Preview {
    AddTaskView(store: TaskStore(persister: InMemoryTaskStore(), seedIfEmpty: true))
}
