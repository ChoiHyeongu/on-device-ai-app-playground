import SwiftUI

struct NewsDigestView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedArticleURL: URL?
    @State private var isShowingWeb = false
    let theme: AppTheme

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                if !viewModel.digestProgressText.isEmpty {
                    Text(viewModel.digestProgressText)
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                        .padding(.horizontal)
                }

                if let digest = viewModel.todayDigest, !digest.articles.isEmpty {
                    NewsCardDeckView(articles: digest.articles, theme: theme) { article in
                        selectedArticleURL = article.url
                        isShowingWeb = true
                    }
                } else {
                    Spacer()
                    Text("No digest yet for today.")
                        .foregroundStyle(theme.secondaryText)
                    Spacer()
                }

                Button {
                    viewModel.performManualDigestRefresh()
                } label: {
                    Label("Refresh Today’s Digest", systemImage: "arrow.clockwise")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                .padding(.bottom, 12)
            }
            .padding(.top)
            .background(background)
            .navigationTitle("Top 10 Briefing")
            .sheet(isPresented: $isShowingWeb) {
                if let selectedArticleURL {
                    ArticleWebView(url: selectedArticleURL)
                        .ignoresSafeArea()
                }
            }
        }
    }

    private var background: some View {
        LinearGradient(colors: [theme.backgroundTop, theme.backgroundBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }
}
