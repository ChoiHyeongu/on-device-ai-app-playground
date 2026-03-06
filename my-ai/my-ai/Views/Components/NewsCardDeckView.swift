import SwiftUI

struct NewsCardDeckView: View {
    let articles: [NewsArticle]
    let theme: AppTheme
    let onOpenArticle: (NewsArticle) -> Void

    @State private var activeIndex: Int = 0
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                ForEach(articles.indices, id: \.self) { index in
                    let article = articles[index]
                    if index >= activeIndex && index < activeIndex + 3 {
                        NewsCard(article: article, theme: theme, onOpen: {
                            onOpenArticle(article)
                        })
                        .offset(x: cardOffset(index: index), y: CGFloat(index - activeIndex) * 10)
                        .scaleEffect(index == activeIndex ? 1.0 : 0.97)
                        .zIndex(Double(100 - index))
                        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: activeIndex)
                    }
                }
            }
            .frame(height: 430)
            .gesture(
                DragGesture(minimumDistance: 15)
                    .onChanged { value in
                        dragOffset = value.translation.width
                    }
                    .onEnded { value in
                        defer { dragOffset = 0 }
                        if value.translation.width < -80 {
                            activeIndex = min(activeIndex + 1, max(0, articles.count - 1))
                        } else if value.translation.width > 80 {
                            activeIndex = max(activeIndex - 1, 0)
                        }
                    }
            )

            if !articles.isEmpty {
                Text("Swipe left/right · \(activeIndex + 1) / \(articles.count)")
                    .font(.caption)
                    .foregroundStyle(theme.secondaryText)
            }
        }
        .padding(.horizontal)
    }

    private func cardOffset(index: Int) -> CGFloat {
        if index == activeIndex {
            return dragOffset
        }
        return 0
    }
}

private struct NewsCard: View {
    let article: NewsArticle
    let theme: AppTheme
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("#\(article.rank)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.accent)
                Spacer()
                Text(article.source)
                    .font(.caption)
                    .foregroundStyle(theme.secondaryText)
            }

            Text(article.title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(theme.primaryText)

            ScrollView {
                MarkdownText(article.summary.isEmpty ? "요약을 생성하는 중입니다..." : article.summary, color: theme.primaryText)
                    .font(.body)
            }

            Button {
                onOpen()
            } label: {
                Label("Read Full Article", systemImage: "safari")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.13), radius: 15, y: 9)
    }
}
