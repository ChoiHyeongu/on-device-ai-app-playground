import SwiftUI

@main
struct my_aiApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .onAppear {
                    appDelegate.appViewModel = viewModel
                    viewModel.bootstrap()
                }
        }
    }
}
