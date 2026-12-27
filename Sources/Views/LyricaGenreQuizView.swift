import SwiftUI

struct LyricaGenreQuizView: View {
    let onComplete: ([String], [String], [String]) -> Void
    let onSkip: () -> Void

    @State private var step: Int = 0
    @State private var languages: Set<String> = []
    @State private var genres: Set<String> = []
    @State private var moods: Set<String> = []

    private let languageOptions = ["English", "Hindi", "Punjabi", "Korean", "Spanish", "Japanese", "Tamil", "Instrumental"]
    private let genreOptions = ["Pop", "Electronic", "Hip-Hop", "Rock", "Lo-Fi", "Indie", "R&B", "Synthwave", "Anime", "Classical"]
    private let moodOptions = ["Chill", "Hype", "Late Night", "Focus", "Heartbreak", "Workout", "Party", "Dreamy"]

    var body: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()
            VStack(spacing: 20) {
                HStack {
                    Text("TUNE LYRICA · \(step + 1)/3")
                        .font(.system(size: 11, weight: .black))
                        .tracking(1.4)
                        .foregroundColor(Color(hex: 0xB9A7FF))
                    Spacer()
                    Button("Skip", action: onSkip)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                }
                Text(stepTitle)
                    .font(.system(size: 24, weight: .black))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(currentOptions, id: \.self) { opt in
                        let selected = isSelected(opt)
                        Button { toggle(opt) } label: {
                            Text(opt)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(selected ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(selected ? Color(hex: 0xB9A7FF) : Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }

                Spacer()

                Button {
                    if step < 2 {
                        step += 1
                    } else {
                        onComplete(Array(languages), Array(genres), Array(moods))
                    }
                } label: {
                    Text(step < 2 ? "Next" : "Finish & Launch")
                        .font(.system(size: 15, weight: .extrabold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(hex: 0xB9A7FF))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(24)
        }
    }

    private var stepTitle: String {
        switch step {
        case 0: return "Pick your song languages"
        case 1: return "Choose favorite genres"
        default: return "Select your usual vibe"
        }
    }

    private var currentOptions: [String] {
        switch step {
        case 0: return languageOptions
        case 1: return genreOptions
        default: return moodOptions
        }
    }

    private func isSelected(_ value: String) -> Bool {
        switch step {
        case 0: return languages.contains(value)
        case 1: return genres.contains(value)
        default: return moods.contains(value)
        }
    }

    private func toggle(_ value: String) {
        switch step {
        case 0: if languages.contains(value) { languages.remove(value) } else { languages.insert(value) }
        case 1: if genres.contains(value) { genres.remove(value) } else { genres.insert(value) }
        default: if moods.contains(value) { moods.remove(value) } else { moods.insert(value) }
        }
    }
}
