import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \GameRecord.date, order: .reverse) private var games: [GameRecord]
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            List {
                ForEach(games) { game in
                    NavigationLink(value: game) {
                        GameRowView(game: game)
                    }
                }
                .onDelete(perform: deleteGames)
            }
            .navigationTitle("History")
            .navigationDestination(for: GameRecord.self) { game in
                GameDetailView(game: game)
            }
            .overlay {
                if games.isEmpty {
                    ContentUnavailableView(
                        "No games yet",
                        systemImage: "gamecontroller",
                        description: Text("Finish a game to see your history here.")
                    )
                }
            }
            .toolbar {
                #if os(iOS)
                if !games.isEmpty {
                    EditButton()
                }
                #endif
            }
        }
    }

    private func deleteGames(at offsets: IndexSet) {
        for offset in offsets {
            modelContext.delete(games[offset])
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: [GameRecord.self, RoundRecord.self], inMemory: true)
}
