import SwiftUI

struct GameDetailView: View {
    let game: GameRecord

    private var sortedRounds: [RoundRecord] {
        game.rounds.sorted { $0.roundNumber < $1.roundNumber }
    }

    var body: some View {
        List {
            Section("Summary") {
                LabeledContent("Date", value: game.date.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Mode", value: game.mode.rawValue)
                if let winner = game.winnerName {
                    LabeledContent("Winner", value: winner)
                } else {
                    LabeledContent("Result", value: "Tie")
                }
            }

            Section("Final Scores") {
                LabeledContent(game.player1Name) {
                    Text(game.player1FinalScore, format: .number)
                        .bold(game.winnerName == game.player1Name)
                }
                LabeledContent(game.player2Name) {
                    Text(game.player2FinalScore, format: .number)
                        .bold(game.winnerName == game.player2Name)
                }
            }

            if !sortedRounds.isEmpty {
                Section("Round History") {
                    ForEach(sortedRounds) { round in
                        HStack {
                            Text("Round \(round.roundNumber)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(game.player1Name): \(round.player1Score)")
                            Text("·")
                                .foregroundStyle(.secondary)
                            Text("\(game.player2Name): \(round.player2Score)")
                        }
                        .font(.callout)
                    }
                }
            }
        }
        .navigationTitle("Game Details")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
