import SwiftData
import SwiftUI

struct RenamePlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name: String
    let player: Player

    init(player: Player) {
        self.player = player
        _name = State(initialValue: player.name)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Player name", text: $name)
            }
            .navigationTitle("Rename Player")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        player.name = trimmedName
                        GameRepository.save(modelContext)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
