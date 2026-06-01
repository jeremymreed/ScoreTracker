import SwiftData
import SwiftUI

struct PlayerListView: View {
    @Query(sort: \Player.createdAt) private var players: [Player]
    @Query private var games: [GameRecord]
    @State private var showsAddPlayer = false

    var body: some View {
        NavigationStack {
            Group {
                if players.isEmpty {
                    ContentUnavailableView(
                        "No Players Yet",
                        systemImage: "person.2",
                        description: Text("Create a profile here or when starting a game.")
                    )
                } else {
                    List(players) { player in
                        NavigationLink {
                            PlayerDetailView(player: player)
                        } label: {
                            PlayerRow(
                                player: player,
                                wins: GameRepository.wins(for: player, games: games),
                                losses: GameRepository.losses(for: player, games: games)
                            )
                        }
                    }
                }
            }
            .navigationTitle("Players")
            .toolbar {
                Button("Add Player", systemImage: "plus") {
                    showsAddPlayer = true
                }
            }
        }
        .sheet(isPresented: $showsAddPlayer) {
            AddPlayerView()
        }
    }
}

private struct PlayerRow: View {
    let player: Player
    let wins: Int
    let losses: Int

    var body: some View {
        VStack(alignment: .leading) {
            Text(player.name)
                .bold()
            Text("\(wins) wins, \(losses) losses")
                .foregroundStyle(.secondary)
        }
    }
}
