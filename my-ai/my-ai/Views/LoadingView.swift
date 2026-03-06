import SwiftUI

struct LoadingView: View {
    let state: ModelLoadingState

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.91, blue: 0.80), Color(red: 0.89, green: 0.95, blue: 0.98)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "newspaper.fill")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundStyle(.black.opacity(0.78))

                Text("Naver Morning Briefing")
                    .font(.system(size: 30, weight: .bold, design: .rounded))

                Text(state.title)
                    .font(.headline)
                    .foregroundStyle(.secondary)

                if case .failed = state.stage {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                } else {
                    ProgressView(value: state.progress)
                        .tint(.black)
                        .frame(maxWidth: 240)

                    Text("\(Int(state.progress * 100))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(30)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: .black.opacity(0.15), radius: 18, y: 10)
            .padding()
        }
    }
}
