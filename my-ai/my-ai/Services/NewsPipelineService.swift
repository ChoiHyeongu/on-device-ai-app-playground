import Foundation

struct NewsPipelineService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchTopArticles(limit: Int = 10) async throws -> [NewsArticle] {
        let (data, _) = try await session.data(from: AppConfig.naverRankingURL)
        let html = String(decoding: data, as: UTF8.self)

        let articleLinks = extractArticleLinks(from: html, limit: limit)
        var articles: [NewsArticle] = []

        for (index, item) in articleLinks.enumerated() {
            let body = (try? await fetchArticleBody(url: item.url)) ?? "본문을 불러오지 못했습니다."
            articles.append(
                NewsArticle(
                    rank: index + 1,
                    title: item.title,
                    url: item.url,
                    body: body
                )
            )
        }

        return articles
    }

    private func extractArticleLinks(from html: String, limit: Int) -> [(title: String, url: URL)] {
        let pattern = #"<a[^>]*href=\"(https://n\.news\.naver\.com/mnews/article/[0-9]+/[0-9]+)[^\"]*\"[^>]*>(.*?)</a>"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return []
        }

        let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
        let matches = regex.matches(in: html, options: [], range: nsRange)
        var unique = Set<String>()
        var results: [(title: String, url: URL)] = []

        for match in matches {
            guard match.numberOfRanges == 3,
                  let urlRange = Range(match.range(at: 1), in: html),
                  let titleRange = Range(match.range(at: 2), in: html)
            else { continue }

            let urlString = String(html[urlRange])
            let cleanedTitle = stripHTML(String(html[titleRange])).trimmingCharacters(in: .whitespacesAndNewlines)

            guard !cleanedTitle.isEmpty,
                  !unique.contains(urlString),
                  let url = URL(string: urlString)
            else { continue }

            unique.insert(urlString)
            results.append((cleanedTitle, url))

            if results.count == limit {
                break
            }
        }

        return results
    }

    private func fetchArticleBody(url: URL) async throws -> String {
        let (data, _) = try await session.data(from: url)
        let html = String(decoding: data, as: UTF8.self)

        let pattern = #"<article[^>]*id=\"dic_area\"[^>]*>(.*?)</article>"#
        let extracted: String
        if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]),
           let match = regex.firstMatch(in: html, options: [], range: NSRange(html.startIndex..<html.endIndex, in: html)),
           let range = Range(match.range(at: 1), in: html) {
            extracted = String(html[range])
        } else {
            extracted = html
        }

        let cleaned = stripHTML(extracted)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if cleaned.isEmpty {
            return "본문을 불러오지 못했습니다."
        }

        return String(cleaned.prefix(2800))
    }

    private func stripHTML(_ input: String) -> String {
        input
            .replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&#39;", with: "'")
    }
}
