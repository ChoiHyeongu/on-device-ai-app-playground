import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    @Published var loadingState = ModelLoadingState(stage: .idle, progress: 0)
    @Published var inputText = ""
    @Published var sessions: [ChatSession] = []
    @Published var selectedSessionID: UUID?
    @Published var isGenerating = false
    @Published var digests: [DailyNewsDigest] = []
    @Published var digestProgressText = ""
    @Published var settings: AppSettings
    @Published var diagnostics: GenerationDiagnostics

    let llmService = LLMService()
    private let pipeline = NewsPipelineService()
    private let store = PersistenceStore.shared
    private var hasBootstrapped = false

    init() {
        self.sessions = store.loadSessions().sorted { $0.updatedAt > $1.updatedAt }
        self.digests = store.loadDigests().sorted { $0.generatedAt > $1.generatedAt }
        self.settings = store.loadSettings()
        self.diagnostics = store.loadDiagnostics()

        if sessions.isEmpty {
            let session = ChatSession(title: "Morning Chat")
            sessions = [session]
            selectedSessionID = session.id
            persistSessions()
        } else {
            selectedSessionID = sessions.first?.id
        }
    }

    deinit {
        Task {
            await llmService.shutdown()
        }
    }

    var currentSession: ChatSession? {
        get {
            guard let selectedSessionID else { return nil }
            return sessions.first { $0.id == selectedSessionID }
        }
        set {
            guard let newValue, let index = sessions.firstIndex(where: { $0.id == newValue.id }) else { return }
            sessions[index] = newValue
            sessions.sort { $0.updatedAt > $1.updatedAt }
            persistSessions()
        }
    }

    var todayDigest: DailyNewsDigest? {
        let key = Self.dayKey(for: Date())
        return digests.first(where: { $0.dateKey == key })
    }

    func bootstrap() {
        guard !hasBootstrapped else { return }
        hasBootstrapped = true

        Task {
            do {
                try await llmService.prepareModel { [weak self] state in
                    Task { @MainActor in
                        self?.loadingState = state
                    }
                }
            } catch {
                if let llmError = error as? LLMService.LLMError, llmError == .sdkInitializerUnavailable {
                    loadingState = ModelLoadingState(stage: .failed("Current Xcode/Swift setting does not expose Zetic LLM initializer."), progress: 0)
                } else {
                    loadingState = ModelLoadingState(stage: .failed("Model load failed: \(error.localizedDescription)"), progress: 0)
                }
                return
            }

            await NotificationService.shared.requestAuthorization()
            NotificationService.shared.scheduleDailyDigestNotification()
            await generateDailyDigestIfNeeded(force: false)
        }
    }

    func selectSession(_ id: UUID) {
        selectedSessionID = id
    }

    func createSession() {
        var session = ChatSession(title: "Session \(sessions.count + 1)")
        session.updatedAt = Date()
        sessions.insert(session, at: 0)
        selectedSessionID = session.id
        persistSessions()
    }

    func deleteSession(_ sessionID: UUID) {
        sessions.removeAll { $0.id == sessionID }
        if sessions.isEmpty {
            createSession()
        } else if selectedSessionID == sessionID {
            selectedSessionID = sessions.first?.id
        }
        persistSessions()
    }

    func sendMessage() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isGenerating else { return }

        if currentSession == nil {
            createSession()
        }

        guard var session = currentSession else { return }

        let userMessage = ChatMessage(role: .user, text: trimmed)
        let assistantID = UUID()
        let assistantMessage = ChatMessage(id: assistantID, role: .assistant, text: "")

        session.messages.append(userMessage)
        session.messages.append(assistantMessage)
        session.updatedAt = Date()
        session.title = userMessage.text.prefix(28).description
        currentSession = session

        let prompt = PromptBuilder.buildChatPrompt(messages: Array(session.messages.dropLast(2)), newUserInput: trimmed)
        inputText = ""
        isGenerating = true

        Task {
            do {
                let runDiagnostics = try await llmService.stream(prompt: prompt) { [weak self] token in
                    await MainActor.run {
                        self?.appendAssistantToken(sessionID: session.id, assistantMessageID: assistantID, token: token)
                    }
                }

                diagnostics = runDiagnostics
                persistDiagnostics()
            } catch {
                appendAssistantToken(sessionID: session.id, assistantMessageID: assistantID, token: "\n\n[Generation stopped or failed]")
            }

            isGenerating = false
        }
    }

    func stopGeneration() {
        Task {
            await llmService.stop()
        }
        isGenerating = false
    }

    func clearHistory() {
        sessions.removeAll()
        store.clearSessions()
        createSession()
    }

    func setTheme(_ theme: ThemeOption) {
        settings.theme = theme
        store.saveSettings(settings)
    }

    func generateDailyDigestIfNeeded(force: Bool) async {
        if !force, todayDigest != nil {
            return
        }

        guard loadingState.stage == .ready else {
            return
        }

        digestProgressText = "Scraping Naver top news..."

        do {
            var fetched = try await pipeline.fetchTopArticles(limit: 10)

            for index in fetched.indices {
                let rank = index + 1
                digestProgressText = "Summarizing article \(rank)/\(fetched.count)..."

                let article = fetched[index]
                let prompt = PromptBuilder.buildNewsSummaryPrompt(title: article.title, body: article.body)

                var summary = ""
                let runDiagnostics = try await llmService.stream(prompt: prompt) { token in
                    summary += token
                }

                diagnostics = runDiagnostics
                persistDiagnostics()

                fetched[index].summary = summary.trimmingCharacters(in: .whitespacesAndNewlines)
            }

            let digest = DailyNewsDigest(dateKey: Self.dayKey(for: Date()), generatedAt: Date(), articles: fetched)
            digests.removeAll { $0.dateKey == digest.dateKey }
            digests.insert(digest, at: 0)
            digests.sort { $0.generatedAt > $1.generatedAt }
            store.saveDigests(digests)
            digestProgressText = ""
        } catch {
            digestProgressText = "Digest failed: \(error.localizedDescription)"
        }
    }

    func performManualDigestRefresh() {
        Task {
            await generateDailyDigestIfNeeded(force: true)
        }
    }

    func performBackgroundRefresh() async -> Bool {
        if loadingState.stage != .ready {
            do {
                try await llmService.prepareModel { _ in }
            } catch {
                return false
            }
        }

        await generateDailyDigestIfNeeded(force: false)
        return todayDigest != nil
    }

    private func appendAssistantToken(sessionID: UUID, assistantMessageID: UUID, token: String) {
        guard var session = sessions.first(where: { $0.id == sessionID }),
              let msgIndex = session.messages.firstIndex(where: { $0.id == assistantMessageID })
        else { return }

        session.messages[msgIndex].text += token
        session.updatedAt = Date()
        currentSession = session
    }

    private func persistSessions() {
        store.saveSessions(sessions)
    }

    private func persistDiagnostics() {
        store.saveDiagnostics(diagnostics)
    }

    private static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
