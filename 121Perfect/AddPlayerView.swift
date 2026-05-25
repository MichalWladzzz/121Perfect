import SwiftUI

struct NewPlayerProfile {
    let name: String
    let emoji: String
    let themeColorName: String
    let favoriteDouble: String
    let note: String
    let startLevel: Int
}

struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var playerName = ""
    @State private var selectedEmoji = "🎯"
    @State private var selectedColorName = "blue"
    @State private var favoriteDouble = "D20"
    @State private var note = ""
    @State private var startLevel = 121

    let onSave: (NewPlayerProfile) -> Void

    private let emojis = ["🎯", "🔥", "🏆", "⚡️", "💎", "🎲", "👑", "🚀", "🧊", "🦾", "⭐️", "🍀"]
    private let doubles = ["D20", "D16", "D18", "D10", "Bull"]
    private let colorNames = ["blue", "green", "red", "purple", "orange", "pink"]

    private var cleanedName: String {
        playerName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        !cleanedName.isEmpty && cleanedName.count <= 18
    }

    var body: some View {
        NavigationStack {
            Form {
                previewSection
                nameSection
                emojiSection
                colorSection
            }
            .navigationTitle("Nowy gracz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        savePlayer()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var previewSection: some View {
        Section {
            VStack(spacing: 12) {
                Text(selectedEmoji)
                    .font(.system(size: 48))
                    .frame(width: 96, height: 96)
                    .background(
                        Circle()
                            .fill(selectedColor.gradient)
                    )

                Text(cleanedName.isEmpty ? "Nowy gracz" : cleanedName)
                    .font(.title2.bold())

                Text("Profil zawodnika")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
        }
    }

    private var nameSection: some View {
        Section("Imię / nick") {
            TextField("Wpisz nick", text: $playerName)
                .textInputAutocapitalization(.words)

            if cleanedName.count > 18 {
                Text("Nick może mieć maksymalnie 18 znaków.")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var emojiSection: some View {
        Section("Ikona gracza") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                ForEach(emojis, id: \.self) { emoji in
                    Button {
                        selectedEmoji = emoji
                    } label: {
                        Text(emoji)
                            .font(.title2)
                            .frame(width: 42, height: 42)
                            .background(
                                Circle()
                                    .fill(selectedEmoji == emoji ? selectedColor.opacity(0.22) : Color.secondary.opacity(0.12))
                            )
                            .overlay {
                                Circle()
                                    .stroke(selectedEmoji == emoji ? selectedColor : .clear, lineWidth: 2)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6)
        }
    }

    private var colorSection: some View {
        Section("Kolor profilu") {
            HStack(spacing: 14) {
                ForEach(colorNames, id: \.self) { colorName in
                    Button {
                        selectedColorName = colorName
                    } label: {
                        Circle()
                            .fill(color(for: colorName))
                            .frame(width: 34, height: 34)
                            .overlay {
                                Circle()
                                    .stroke(.primary.opacity(selectedColorName == colorName ? 0.75 : 0), lineWidth: 3)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6)
        }
    }

    private var selectedColor: Color {
        color(for: selectedColorName)
    }

    private func color(for name: String) -> Color {
        switch name {
        case "green": return .green
        case "red": return .red
        case "purple": return .purple
        case "orange": return .orange
        case "pink": return .pink
        default: return .blue
        }
    }

    private func savePlayer() {
        guard canSave else { return }

        let profile = NewPlayerProfile(
            name: cleanedName,
            emoji: selectedEmoji,
            themeColorName: selectedColorName,
            favoriteDouble: favoriteDouble,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            startLevel: startLevel
        )

        onSave(profile)
        dismiss()
    }
}
