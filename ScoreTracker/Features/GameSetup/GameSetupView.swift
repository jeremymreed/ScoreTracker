import SwiftData
import SwiftUI

struct GameSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.createdAt) private var players: [Player]
    @State private var playerOneID: UUID?
    @State private var playerTwoID: UUID?
    @State private var newPlayerOneName = ""
    @State private var newPlayerTwoName = ""
    @State private var usesTargetScore = false
    @State private var targetScore = 10

    let games: [GameRecord]
    let onStart: (GameRecord) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Players") {
                    PlayerSetupRow(
                        title: "Player 1",
                        tint: .orange,
                        players: players,
                        selectedPlayerID: $playerOneID,
                        newPlayerName: $newPlayerOneName
                    )
                    PlayerSetupRow(
                        title: "Player 2",
                        tint: .blue,
                        players: players,
                        selectedPlayerID: $playerTwoID,
                        newPlayerName: $newPlayerTwoName
                    )
                }

                Section("Winning") {
                    Toggle("Use target score", isOn: $usesTargetScore)
                    if usesTargetScore {
                        Stepper("Target score: \(targetScore)", value: $targetScore)
                    }
                }
            }
            .navigationTitle("New Game")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start Game", systemImage: "play.fill") {
                        startGame()
                    }
                    .disabled(canStart == false)
                }
            }
        }
    }

    private var canStart: Bool {
        guard playerOneID != playerTwoID || playerOneID == nil else {
            return false
        }
        return resolvedPlayerOneIsValid && resolvedPlayerTwoIsValid
    }

    private var resolvedPlayerOneIsValid: Bool {
        playerOneID != nil || trimmed(newPlayerOneName).isEmpty == false
    }

    private var resolvedPlayerTwoIsValid: Bool {
        playerTwoID != nil || trimmed(newPlayerTwoName).isEmpty == false
    }

    private func startGame() {
        let playerOne = resolvePlayer(id: playerOneID, newName: newPlayerOneName)
        let playerTwo = resolvePlayer(id: playerTwoID, newName: newPlayerTwoName)
        guard playerOne.id != playerTwo.id else {
            return
        }

        let game = GameRepository.startGame(
            playerOne: playerOne,
            playerTwo: playerTwo,
            targetScore: usesTargetScore ? targetScore : nil,
            existingGames: games,
            in: modelContext
        )
        onStart(game)
        dismiss()
    }

    private func resolvePlayer(id: UUID?, newName: String) -> Player {
        if let id, let player = players.first(where: { $0.id == id }) {
            return player
        }
        return GameRepository.createPlayer(named: trimmed(newName), in: modelContext)
    }

    private func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private struct PlayerSetupRow: View {
    let title: String
    let tint: Color
    let players: [Player]
    @Binding var selectedPlayerID: UUID?
    @Binding var newPlayerName: String

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .bold()
                .foregroundStyle(tint)
            Picker("Existing profile", selection: $selectedPlayerID) {
                Text("Create new profile").tag(nil as UUID?)
                ForEach(players) { player in
                    Text(verbatim: "\(player.name) - \(player.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .tag(player.id as UUID?)
                }
            }
            if selectedPlayerID == nil {
                TextField("New player name", text: $newPlayerName)
            }
        }
    }
}
