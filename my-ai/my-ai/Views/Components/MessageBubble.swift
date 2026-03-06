import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage
    let theme: AppTheme

    var body: some View {
        HStack {
            if message.role == .assistant {
                bubble
                Spacer(minLength: 48)
            } else {
                Spacer(minLength: 48)
                bubble
            }
        }
    }

    private var bubble: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(message.role == .assistant ? "AI" : "You")
                .font(.caption2)
                .foregroundStyle(theme.secondaryText)
            MarkdownText(message.text, color: theme.primaryText)
        }
        .padding(12)
        .background(message.role == .assistant ? theme.card : theme.accent.opacity(0.22))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
