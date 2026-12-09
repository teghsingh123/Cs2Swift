import SwiftUI

@main
struct App14formsApp: App {
    var body: some Scene {
        WindowGroup {
            CSScreenView().task { await start() }
        }
    }
}

private var started = false

@MainActor private func start() async {
    if started { return }
    started = true
    do {
        Program.main()
    } catch {
        CSScreen.message(String(describing: error), "Error")
    }
}
