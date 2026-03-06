import Foundation
import SwiftUI

struct DiagnosticsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let theme: AppTheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    infoCard(title: "Model") {
                        row("Model ID", AppConfig.modelID)
                        row("Personal Key", maskedKey(AppConfig.personalKey))
                        row("Status", viewModel.loadingState.title)
                    }

                    infoCard(title: "Last Generation") {
                        row("Run Time", formatSeconds(viewModel.diagnostics.lastDuration))
                        row("Token Count", "\(viewModel.diagnostics.lastTokenCount)")
                        row("Timestamp", viewModel.diagnostics.lastRunAt?.formatted(date: .abbreviated, time: .shortened) ?? "-")
                    }

                    infoCard(title: "Raw Log") {
                        Text(viewModel.diagnostics.lastRawLog.isEmpty ? "No generation yet." : viewModel.diagnostics.lastRawLog)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .font(.system(.footnote, design: .monospaced))
                            .foregroundStyle(theme.primaryText)
                    }
                }
                .padding()
            }
            .background(LinearGradient(colors: [theme.backgroundTop, theme.backgroundBottom], startPoint: .top, endPoint: .bottom))
            .navigationTitle("Diagnostics")
        }
    }

    private func infoCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(theme.primaryText)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func row(_ key: String, _ value: String) -> some View {
        HStack {
            Text(key)
                .foregroundStyle(theme.secondaryText)
            Spacer()
            Text(value)
                .foregroundStyle(theme.primaryText)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }

    private func maskedKey(_ key: String) -> String {
        guard key.count > 8 else { return "********" }
        let prefix = key.prefix(4)
        let suffix = key.suffix(4)
        return "\(prefix)••••••\(suffix)"
    }

    private func formatSeconds(_ value: TimeInterval) -> String {
        String(format: "%.2fs", value)
    }
}
