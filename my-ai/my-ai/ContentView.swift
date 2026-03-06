import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        if viewModel.loadingState.stage == .ready {
            MainTabView()
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
        } else {
            LoadingView(state: viewModel.loadingState)
        }
    }
}

private struct MainTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    private var theme: AppTheme {
        AppTheme.from(viewModel.settings.theme)
    }

    var body: some View {
        TabView {
            NewsDigestView(theme: theme)
                .tabItem {
                    Label("Today", systemImage: "sun.max.fill")
                }

            ChatView(theme: theme)
                .tabItem {
                    Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                }

            SessionsView(theme: theme)
                .tabItem {
                    Label("Sessions", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                }

            SettingsView(theme: theme)
                .tabItem {
                    Label("Settings", systemImage: "slider.horizontal.3")
                }

            DiagnosticsView(theme: theme)
                .tabItem {
                    Label("Diagnostics", systemImage: "wrench.and.screwdriver.fill")
                }
        }
        .tint(theme.accent)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppViewModel())
}
