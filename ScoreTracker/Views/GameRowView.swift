import SwiftUI

struct GameRowView: View {
    let game: GameRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(game.player1Name)
                    .bold(game.winnerName == game.player1Name)
                Spacer()
                Text(game.player1FinalScore, format: .number)
                    .bold(game.winnerName == game.player1Name)
            }
            HStack {
                Text(game.player2Name)
                    .bold(game.winnerName == game.player2Name)
                Spacer()
                Text(game.player2FinalScore, format: .number)
                    .bold(game.winnerName == game.player2Name)
            }
            HStack {
                Text(game.mode.rawValue)
                Spacer()
                Text(game.date.formatted(date: .abbreviated, time: .omitted))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
