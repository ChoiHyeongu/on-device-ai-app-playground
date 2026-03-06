import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let theme: AppTheme

    var body: some View {
        NavigationStack {
            Form {
                Section("Theme") {
                    Picker("Theme", selection: Binding(
                        get: { viewModel.settings.theme },
                        set: { viewModel.setTheme($0) }
                    )) {
                        ForEach(ThemeOption.allCases) { option in
                            Text(option.displayName).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Data") {
                    Button("Clear Chat History", role: .destructive) {
                        viewModel.clearHistory()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(LinearGradient(colors: [theme.backgroundTop, theme.backgroundBottom], startPoint: .top, endPoint: .bottom))
            .navigationTitle("Settings")
        }
    }
}
