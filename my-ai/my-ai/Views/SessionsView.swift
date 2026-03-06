import SwiftUI

struct SessionsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let theme: AppTheme

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.sessions) { session in
                    Button {
                        viewModel.selectSession(session.id)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(session.title)
                                    .font(.headline)
                                    .foregroundStyle(theme.primaryText)
                                Text(session.updatedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(theme.secondaryText)
                            }
                            Spacer()
                            if viewModel.selectedSessionID == session.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(theme.accent)
                            }
                        }
                    }
                    .listRowBackground(theme.card)
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        viewModel.deleteSession(viewModel.sessions[index].id)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(LinearGradient(colors: [theme.backgroundTop, theme.backgroundBottom], startPoint: .top, endPoint: .bottom))
            .navigationTitle("Sessions")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.createSession()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}
