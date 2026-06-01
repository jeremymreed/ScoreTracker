import SwiftData
import SwiftUI

struct PlayerDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameRecord.createdAt, order: .reverse) private var games: [GameRecord]
    @State private var showsRenameSheet = false
    @State private var showsDeleteConfirmation = false
    @State private var showsDeletionBlockedAlert = false
    let player: Player

    var body: some View {
        List {
            Section("Record") {
                LabeledContent("Wins", value: wins.formatted())
                LabeledContent("Losses", value: losses.formatted())
            }
            Section("Games") {
                if relatedGames.isEmpty {
                    Text("No completed games")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(relatedGames) { game in
                        NavigationLink {
                            GameSummaryView(game: game)
                        } label: {
                            Text(verbatim: "\(game.playerOneNameSnapshot) \(game.playerOneScore) - \(game.playerTwoScore) \(game.playerTwoNameSnapshot)")
                        }
                    }
                }
            }
        }
        .navigationTitle(player.name)
        .toolbar {
            ToolbarItemGroup {
                Button("Rename", systemImage: "pencil") {
                    showsRenameSheet = true
                }
                Button("Delete", systemImage: "trash", role: .destructive) {
                    showsDeleteConfirmation = true
                }
            }
        }
        .sheet(isPresented: $showsRenameSheet) {
            RenamePlayerView(player: player)
        }
        .confirmationDialog("Delete \(player.name)?", isPresented: $showsDeleteConfirmation) {
            Button("Delete Player", role: .destructive) {
                if GameRepository.delete(player, games: games, in: modelContext) {
                    dismiss()
                } else {
                    showsDeletionBlockedAlert = true
                }
            }
        }
        .alert("Player Cannot Be Deleted", isPresented: $showsDeletionBlockedAlert) {
            Button("OK") {}
        } message: {
            Text("Delete this player's games before deleting the profile.")
        }
    }

    private var relatedGames: [GameRecord] {
        games.filter {
            $0.lifecycleState == .completed
                && ($0.playerOne?.id == player.id || $0.playerTwo?.id == player.id)
        }
    }

    private var wins: Int {
        GameRepository.wins(for: player, games: games)
    }

    private var losses: Int {
        GameRepository.losses(for: player, games: games)
    }
}
