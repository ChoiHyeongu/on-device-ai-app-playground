import SwiftUI

struct MarkdownText: View {
    let value: String
    let color: Color

    init(_ value: String, color: Color) {
        self.value = value
        self.color = color
    }

    var body: some View {
        if let attributed = try? AttributedString(markdown: value) {
            Text(attributed)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Text(value)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
