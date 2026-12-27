import SwiftUI

@main
struct SpecBoardApp: App {
    @StateObject private var store: TaskStore

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-uitest-reset") {
            UserDefaultsTaskStore().clear()
        }
        _store = StateObject(wrappedValue: TaskStore(persister: UserDefaultsTaskStore()))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
