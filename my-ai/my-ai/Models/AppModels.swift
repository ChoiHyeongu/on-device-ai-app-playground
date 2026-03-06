import Foundation

struct ChatMessage: Identifiable, Codable, Hashable {
    enum Role: String, Codable {
        case user
        case assistant
    }

    let id: UUID
    let role: Role
    var text: String
    let createdAt: Date

    init(id: UUID = UUID(), role: Role, text: String, createdAt: Date = Date()) {
        self.id = id
        self.role = role
        self.text = text
        self.createdAt = createdAt
    }
}

struct ChatSession: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date
    var messages: [ChatMessage]

    init(id: UUID = UUID(), title: String = "New Session", createdAt: Date = Date(), updatedAt: Date = Date(), messages: [ChatMessage] = []) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.messages = messages
    }
}

struct NewsArticle: Identifiable, Codable, Hashable {
    let id: UUID
    let rank: Int
    let title: String
    let url: URL
    var source: String
    var body: String
    var summary: String

    init(id: UUID = UUID(), rank: Int, title: String, url: URL, source: String = "Naver", body: String = "", summary: String = "") {
        self.id = id
        self.rank = rank
        self.title = title
        self.url = url
        self.source = source
        self.body = body
        self.summary = summary
    }
}

struct DailyNewsDigest: Identifiable, Codable, Hashable {
    let id: UUID
    let dateKey: String
    let generatedAt: Date
    var articles: [NewsArticle]

    init(id: UUID = UUID(), dateKey: String, generatedAt: Date = Date(), articles: [NewsArticle]) {
        self.id = id
        self.dateKey = dateKey
        self.generatedAt = generatedAt
        self.articles = articles
    }
}

enum ThemeOption: String, CaseIterable, Codable, Identifiable {
    case sunrise
    case slate
    case mint

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sunrise: return "Sunrise"
        case .slate: return "Slate"
        case .mint: return "Mint"
        }
    }
}

struct AppSettings: Codable {
    var theme: ThemeOption = .sunrise
}

struct GenerationDiagnostics: Codable {
    var lastDuration: TimeInterval = 0
    var lastTokenCount: Int = 0
    var lastRunAt: Date? = nil
    var lastRawLog: String = ""
}

struct ModelLoadingState: Equatable {
    enum Stage: Equatable {
        case idle
        case downloading
        case loading
        case ready
        case failed(String)
    }

    var stage: Stage = .idle
    var progress: Double = 0

    var title: String {
        switch stage {
        case .idle: return "Preparing"
        case .downloading: return "Downloading Model"
        case .loading: return "Loading Model"
        case .ready: return "Model Ready"
        case let .failed(message): return message
        }
    }
}
