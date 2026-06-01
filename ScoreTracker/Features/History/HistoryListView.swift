import SwiftData
import SwiftUI

struct HistoryListView: View {
    @Query(sort: \GameRecord.createdAt, order: .reverse) private var games: [GameRecord]

    var body: some View {
        NavigationStack {
            Group {
                if completedGames.isEmpty {
                    ContentUnavailableView(
                        "No Games Yet",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Completed games will appear here.")
                    )
                } else {
                    List(completedGames) { game in
                        NavigationLink {
                            GameSummaryView(game: game)
                        } label: {
                            GameHistoryRow(game: game)
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }

    private var completedGames: [GameRecord] {
        games.filter { $0.lifecycleState == .completed }
    }
}

private struct GameHistoryRow: View {
    let game: GameRecord

    var body: some View {
        VStack(alignment: .leading) {
            Text(verbatim: "\(game.playerOneNameSnapshot) \(game.playerOneScore) - \(game.playerTwoScore) \(game.playerTwoNameSnapshot)")
                .bold()
            Text("\(game.winnerNameSnapshot) won")
                .foregroundStyle(.secondary)
            if let completedAt = game.completedAt {
                Text(completedAt, format: .dateTime.month(.abbreviated).day().year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
