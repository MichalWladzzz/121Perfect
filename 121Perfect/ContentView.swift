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
                GameMainView(player: player)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                AddPlayerView { name in
                    let newPlayer = Player(name: name)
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
            Image(systemName: "person.3.slash")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
            Text("Brak graczy")
                .font(.title2.bold())
            Text("Dodaj pierwszego gracza, aby zacząć rozgrywkę.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                isShowingAddSheet = true
            } label: {
                Label("Dodaj gracza", systemImage: "plus")
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 4)
        }
    }

    private func deleteItem(at offsets: IndexSet) {
        offsets.map { players[$0] }.forEach(modelContext.delete)
        try? modelContext.save()
    }
}

struct PlayerRow: View {
    let player: Player

    var body: some View {
        HStack(spacing: 14) {
            avatar
            VStack(alignment: .leading, spacing: 2) {
                Text(player.name)
                    .font(.headline)
            }
            Spacer()
            legsBadge
        }
        .padding(.vertical, 4)
    }

    private var avatar: some View {
        Text(player.name.prefix(1).uppercased())
            .font(.headline)
            .frame(width: 42, height: 42)
            .background(avatarColor.opacity(0.18))
            .foregroundStyle(avatarColor)
            .clipShape(Circle())
    }

    private var legsBadge: some View {
        Text("\(player.legsWon)")
            .font(.title3.bold())
            .foregroundStyle(player.legsWon > 0 ? .blue : .secondary)
            .frame(minWidth: 36)
    }

    private var avatarColor: Color {
        let colors: [Color] = [.blue, .purple, .teal, .orange, .pink, .green]
        let index = abs(player.name.hashValue) % colors.count
        return colors[index]
    }
}
