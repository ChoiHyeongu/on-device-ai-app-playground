import Foundation

final class PersistenceStore {
    static let shared = PersistenceStore()

    private let defaults = UserDefaults.standard
    private let sessionsKey = "chat_sessions_v1"
    private let digestsKey = "daily_digests_v1"
    private let settingsKey = "app_settings_v1"
    private let diagnosticsKey = "diagnostics_v1"

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadSessions() -> [ChatSession] {
        load([ChatSession].self, forKey: sessionsKey) ?? []
    }

    func saveSessions(_ sessions: [ChatSession]) {
        save(sessions, forKey: sessionsKey)
    }

    func clearSessions() {
        defaults.removeObject(forKey: sessionsKey)
    }

    func loadDigests() -> [DailyNewsDigest] {
        load([DailyNewsDigest].self, forKey: digestsKey) ?? []
    }

    func saveDigests(_ digests: [DailyNewsDigest]) {
        save(digests, forKey: digestsKey)
    }

    func loadSettings() -> AppSettings {
        load(AppSettings.self, forKey: settingsKey) ?? AppSettings()
    }

    func saveSettings(_ settings: AppSettings) {
        save(settings, forKey: settingsKey)
    }

    func loadDiagnostics() -> GenerationDiagnostics {
        load(GenerationDiagnostics.self, forKey: diagnosticsKey) ?? GenerationDiagnostics()
    }

    func saveDiagnostics(_ diagnostics: GenerationDiagnostics) {
        save(diagnostics, forKey: diagnosticsKey)
    }

    private func load<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}
