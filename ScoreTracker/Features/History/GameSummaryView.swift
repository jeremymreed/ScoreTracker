import SwiftData
import SwiftUI

struct GameSummaryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showsEditSheet = false
    @State private var showsDeleteConfirmation = false
    let game: GameRecord

    var body: some View {
        List {
            Section("Result") {
                LabeledContent("Winner", value: game.winnerNameSnapshot)
                LabeledContent(game.playerOneNameSnapshot, value: game.playerOneScore.formatted())
                LabeledContent(game.playerTwoNameSnapshot, value: game.playerTwoScore.formatted())
                if let completedAt = game.completedAt {
                    LabeledContent("Completed", value: completedAt.formatted(date: .abbreviated, time: .shortened))
                }
            }
        }
        .navigationTitle("Game Summary")
        .toolbar {
            ToolbarItemGroup {
                Button("Edit", systemImage: "pencil") {
                    showsEditSheet = true
                }
                Button("Delete", systemImage: "trash", role: .destructive) {
                    showsDeleteConfirmation = true
                }
            }
        }
        .sheet(isPresented: $showsEditSheet) {
            EditGameView(game: game)
        }
        .confirmationDialog("Delete this game?", isPresented: $showsDeleteConfirmation) {
            Button("Delete Game", role: .destructive) {
                GameRepository.delete(game, in: modelContext)
                dismiss()
            }
        }
    }
}
