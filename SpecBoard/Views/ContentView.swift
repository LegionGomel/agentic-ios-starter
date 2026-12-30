import SwiftUI

struct ContentView: View {
    private enum ActiveSheet: Identifiable {
        case add
        case edit(DeliveryTask)

        var id: String {
            switch self {
            case .add:
                return "add"
            case .edit(let task):
                return "edit-\(task.id.uuidString)"
            }
        }
    }

    @ObservedObject var store: TaskStore
    @State private var activeSheet: ActiveSheet?
    @State private var selectedStage: TaskStage?

    private var visibleTasks: [DeliveryTask] {
        store.tasks(in: selectedStage)
    }

    var body: some View {
        NavigationStack {
            List {
                StatsHeaderView(store: store)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                StageFilterBar(store: store, selectedStage: $selectedStage)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 4, trailing: 0))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                if store.tasks.isEmpty && selectedStage == nil {
                    EmptyStateView { activeSheet = .add }
                        .listRowInsets(EdgeInsets(top: 24, leading: 16, bottom: 24, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else if visibleTasks.isEmpty {
                    FilteredEmptyStateView(stage: selectedStage) {
                        withAnimation(.snappy) {
                            selectedStage = nil
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(visibleTasks) { task in
                            TaskRowView(
                                task: task,
                                onAdvance: {
                                    withAnimation(.snappy) {
                                        _ = store.advance(task)
                                    }
                                },
                                onEdit: {
                                    activeSheet = .edit(task)
                                }
                            )
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation(.snappy) {
                                        store.delete(task)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("delete-\(task.title)")
                            }
                        }
                    } header: {
                        HStack(alignment: .firstTextBaseline) {
                            Text("DELIVERY PIPELINE")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                                .tracking(0.8)
                            Spacer()
                            Text(visibleTasks.count == 1 ? "1 task" : "\(visibleTasks.count) tasks")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .textCase(nil)
                        .padding(.horizontal, 4)
                        .padding(.top, 8)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("SpecBoard")
            .toolbar {
                AddTaskToolbar { activeSheet = .add }
            }
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .add:
                    AddTaskView(store: store)
                case .edit(let task):
                    EditTaskView(store: store, task: task)
                }
            }
        }
    }
}

private struct AddTaskToolbar: ToolbarContent {
    let onAdd: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: onAdd) {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
            }
            .accessibilityLabel("Add task")
            .accessibilityIdentifier("addTaskButton")
        }
    }
}

#Preview("With sample tasks") {
    ContentView(store: TaskStore(persister: InMemoryTaskStore(), seedIfEmpty: true))
}

#Preview("Empty") {
    ContentView(store: TaskStore(persister: InMemoryTaskStore(), seedIfEmpty: false))
}
