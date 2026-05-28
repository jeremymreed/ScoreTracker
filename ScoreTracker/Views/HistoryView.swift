import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \GameRecord.date, order: .reverse) private var games: [GameRecord]
    @Environment(\.modelContext) private var modelContext
    var onBack: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if games.isEmpty {
                    ContentUnavailableView(
                        "No Games Yet",
                        systemImage: "gamecontroller",
                        description: Text("Finish a game to see it here.")
                    )
                } else {
                    List {
                        ForEach(games) { game in
                            NavigationLink {
                                GameDetailView(game: game)
                            } label: {
                                GameRow(game: game)
                            }
                        }
                        .onDelete(perform: deleteGames)
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button("Done", action: onBack)
                }
            }
        }
    }

    private func deleteGames(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(games[index])
        }
    }
}

private struct GameRow: View {
    let game: GameRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(game.player1Name) vs \(game.player2Name)")
                    .font(.headline)
                Spacer()
                Text(game.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack {
                Text(resultText)
                    .font(.subheadline)
                    .foregroundStyle(game.winnerName != nil ? .primary : .secondary)
                Spacer()
                Text(game.mode.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.15))
                    .foregroundStyle(Color.accentColor)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }

    private var resultText: String {
        if let winner = game.winnerName {
            return "\(winner) won · \(game.player1FinalScore)–\(game.player2FinalScore)"
        }
        return "Tie · \(game.player1FinalScore)–\(game.player2FinalScore)"
    }
}

struct GameDetailView: View {
    let game: GameRecord

    var body: some View {
        List {
            Section("Result") {
                LabeledContent("Date") { Text(game.date, style: .date) }
                LabeledContent("Mode", value: game.mode.rawValue)
                LabeledContent("Outcome",
                               value: game.winnerName.map { "\($0) wins" } ?? "Tie")
                LabeledContent(game.player1Name, value: "\(game.player1FinalScore)")
                LabeledContent(game.player2Name, value: "\(game.player2FinalScore)")
            }

            let sorted = game.rounds.sorted { $0.roundNumber < $1.roundNumber }
            if !sorted.isEmpty {
                Section("Rounds") {
                    ForEach(sorted) { round in
                        RoundDetailRow(round: round,
                                       p1Name: game.player1Name,
                                       p2Name: game.player2Name)
                    }
                }
            }
        }
        .navigationTitle("\(game.player1Name) vs \(game.player2Name)")
    }
}

private struct RoundDetailRow: View {
    let round: RoundRecord
    let p1Name: String
    let p2Name: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Round \(round.roundNumber)").font(.headline)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(p1Name).font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        Text(gained: round.player1Gained)
                        Text("→ \(round.player1Total)").foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(p2Name).font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        Text("→ \(round.player2Total)").foregroundStyle(.secondary)
                        Text(gained: round.player2Gained)
                    }
                    .font(.subheadline)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private extension Text {
    init(gained n: Int) {
        let label = n >= 0 ? "+\(n)" : "\(n)"
        self = Text(label)
            .foregroundStyle(n > 0 ? Color.green : (n < 0 ? Color.red : Color.secondary))
            .fontWeight(.semibold)
    }
}
