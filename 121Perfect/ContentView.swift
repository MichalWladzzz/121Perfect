import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.name) private var players: [Player]
    
    @State private var isShowingAddSheet = false
    @State private var playerToEdit: Player? = nil
    
    var body: some View {
        NavigationStack {   
            Group {
                if players.isEmpty {
                    emptyState
                } else {
                    playerList
                }
            }
            .navigationTitle("Gracze")
            .navigationDestination(for: Player.self) { player in
                PlayerProfileView(player: player)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                AddPlayerView { profile in
                    let newPlayer = Player(
                        name: profile.name,
                        emoji: profile.emoji,
                        themeColorName: profile.themeColorName,
                        favoriteDouble: profile.favoriteDouble,
                        note: profile.note,
                        currentLevel: profile.startLevel
                    )
                    
                    modelContext.insert(newPlayer)
                    try? modelContext.save()
                }
            }
            .sheet(item: $playerToEdit) { player in
                EditPlayerView(player: player) {
                    try? modelContext.save()
                }
            }
        }
    }


    private var playerList: some View {
        List {
            ForEach(players) { player in
                NavigationLink(value: player) {
                    PlayerRow(player: player)
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .contextMenu {
                    Button {
                        playerToEdit = player
                    } label: {
                        Label("Edytuj", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        modelContext.delete(player)
                        try? modelContext.save()
                    } label: {
                        Label("Usuń", systemImage: "trash")
                    }
                }
            }
            .onDelete(perform: deleteItem)
        }
        .listStyle(.insetGrouped)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)

            Text("Dodaj pierwszego gracza")
                .font(.title2.bold())

        }
    }

    private func deleteItem(at offsets: IndexSet) {
        offsets.map { players[$0] }.forEach(modelContext.delete)
        try? modelContext.save()
    }
}

struct PlayerRow: View {
    let player: Player

    private var profileColor: Color {
        switch player.themeColorName {
        case "green": return .green
        case "red": return .red
        case "purple": return .purple
        case "orange": return .orange
        case "pink": return .pink
        default: return .blue
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            avatar

            Text(player.name)
                .font(.headline)

            Spacer()
        }
        .padding(.vertical, 6)
    }

    private var avatar: some View {
        Text(player.emoji)
            .font(.title3)
            .frame(width: 42, height: 42)
            .background(profileColor.opacity(0.18))
            .clipShape(Circle())
    }
}
