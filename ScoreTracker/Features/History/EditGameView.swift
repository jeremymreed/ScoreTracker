import SwiftData
import SwiftUI

struct EditGameView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var playerOneScore: Int
    @State private var playerTwoScore: Int
    @State private var winnerID: UUID?
    let game: GameRecord

    init(game: GameRecord) {
        self.game = game
        _playerOneScore = State(initialValue: game.playerOneScore)
        _playerTwoScore = State(initialValue: game.playerTwoScore)
        _winnerID = State(initialValue: game.winner?.id)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Scores") {
                    Stepper(value: $playerOneScore) {
                        Text(verbatim: "\(game.playerOneNameSnapshot): \(playerOneScore)")
                    }
                    Stepper(value: $playerTwoScore) {
                        Text(verbatim: "\(game.playerTwoNameSnapshot): \(playerTwoScore)")
                    }
                }
                Section("Winner") {
                    Picker("Winner", selection: $winnerID) {
                        if let playerOne = game.playerOne {
                            Text(playerOne.name).tag(playerOne.id as UUID?)
                        }
                        if let playerTwo = game.playerTwo {
                            Text(playerTwo.name).tag(playerTwo.id as UUID?)
                        }
                    }
                }
            }
            .navigationTitle("Edit Game")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        save()
                    }
                    .disabled(selectedWinner == nil)
                }
            }
        }
    }

    private var selectedWinner: Player? {
        if game.playerOne?.id == winnerID {
            return game.playerOne
        }
        if game.playerTwo?.id == winnerID {
            return game.playerTwo
        }
        return nil
    }

    private func save() {
        guard let selectedWinner else {
            return
        }
        game.playerOneScore = playerOneScore
        game.playerTwoScore = playerTwoScore
        game.winner = selectedWinner
        game.winnerNameSnapshot = selectedWinner.name
        GameRepository.save(modelContext)
        dismiss()
    }
}
