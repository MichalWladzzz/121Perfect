import Foundation
import SwiftUI

struct EditPlayerView: View {
    @Bindable var player: Player
    private let colorNames = ["blue", "green", "red", "purple", "orange", "pink"]
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Dane gracza") {
                    TextField("Imię", text: $player.name)
                    Stepper("Legi: \(player.legsWon)", value: $player.legsWon, in: 0...999)
                }
                Section("Kolor profilu") {
                    HStack(spacing: 14) {
                        ForEach(colorNames, id: \.self) { colorName in
                            Button {
                                player.themeColorName = colorName
                            } label: {
                                Circle()
                                    .fill(color(for: colorName))
                                    .frame(width: 34, height: 34)
                                    .overlay {
                                        Circle()
                                            .stroke(
                                                .primary.opacity(player.themeColorName == colorName ? 0.75 : 0),
                                                lineWidth: 3
                                            )
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Edytuj gracza")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Gotowe") {
                        onSave()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }
            }
        }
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
}

#Preview {
    let player = Player(name: "Janusko")
    EditPlayerView(player: player, onSave: {})
}
