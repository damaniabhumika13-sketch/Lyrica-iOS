import SwiftUI

struct LyricaBrandingIntroView: View {
    let onFinish: () -> Void
    @State private var remaining: Int = 10
    @State private var progress: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.96).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("LYRICA")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .tracking(6)
                    .foregroundColor(Color(hex: 0xB9A7FF))
                Text("Made by Shivaansh Parikh")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                ProgressView(value: progress)
                    .tint(Color(hex: 0xB9A7FF))
                    .padding(.horizontal, 16)
                Button {
                    if remaining <= 0 { onFinish() }
                } label: {
                    Text(remaining <= 0 ? "Continue" : "Continue (\(remaining)s)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(remaining <= 0 ? .black : .white.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(remaining <= 0 ? Color(hex: 0xB9A7FF) : Color.white.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(remaining > 0)
            }
            .padding(28)
            .background(Color(hex: 0x0A0A10))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color(hex: 0xB9A7FF).opacity(0.35), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 28)
        }
        .task {
            let totalSteps = 100
            for step in 1...totalSteps {
                try? await Task.sleep(nanoseconds: 100_000_000)
                progress = Double(step) / Double(totalSteps)
                remaining = max(0, 10 - (step / 10))
            }
            remaining = 0
        }
    }
}
