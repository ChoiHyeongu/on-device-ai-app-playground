import Foundation

enum PromptBuilder {
    static func buildChatPrompt(messages: [ChatMessage], newUserInput: String) -> String {
        var lines: [String] = []
        lines.append("System: You are a concise Korean assistant. Keep responses practical and readable.")

        for message in messages {
            switch message.role {
            case .user:
                lines.append("User: \(message.text)")
            case .assistant:
                lines.append("Assistant: \(message.text)")
            }
        }

        lines.append("User: \(newUserInput)")
        lines.append("Assistant:")
        return lines.joined(separator: "\n")
    }

    static func buildNewsSummaryPrompt(title: String, body: String) -> String {
        """
        System: 당신은 뉴스 요약 에디터입니다. 핵심 사실만 유지하고 과장 표현을 제거하세요.
        User: 아래 기사 내용을 한국어 2-3문장으로 간결하게 요약하세요. 마지막에 독자가 확인해야 할 포인트를 한 문장으로 추가하세요.
        제목: \(title)
        본문:
        \(body)
        Assistant:
        """
    }
}
