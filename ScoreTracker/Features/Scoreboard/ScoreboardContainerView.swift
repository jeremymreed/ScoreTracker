import SwiftData
import SwiftUI

struct ScoreboardContainerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameRecord.createdAt, order: .reverse) private var games: [GameRecord]
    @AppStorage("soundEffectsEnabled") private var soundEffectsEnabled = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @Binding var selectedTab: AppTab
    @State private var displayedGameID: UUID?
    @State private var showsSetup = false
    @State private var gameToCelebrate: GameRecord?
    @State private var showsDiscardConfirmation = false
    @State private var showsManualWinnerSelection = false
    @State private var showsExistingGameConfirmation = false

    var body: some View {
        NavigationStack {
            Group {
                if let displayedGame {
                    ScoreboardView(
                        game: displayedGame,
                        onAdjustScore: { playerNumber, amount in
                            adjustScore(playerNumber: playerNumber, amount: amount, game: displayedGame)
                        },
                        onPause: { pause(displayedGame) },
                        onReset: { showsDiscardConfirmation = true },
                        onEnd: { showsManualWinnerSelection = true }
                    )
                } else {
                    ScoreboardHomeView(
                        onNewGame: startNewGame,
                        onHistory: { selectedTab = .history }
                    )
                }
            }
            .navigationTitle("ScoreTracker")
        }
        .sheet(isPresented: $showsSetup) {
            GameSetupView(games: games) { game in
                displayedGameID = game.id
            }
        }
        .sheet(item: $gameToCelebrate) { game in
            CelebrationView(game: game) {
                showsSetup = true
            }
        }
        .confirmationDialog("Choose the winner", isPresented: $showsManualWinnerSelection) {
            if let game = displayedGame {
                if let playerOne = game.playerOne {
                    Button(playerOne.name) {
                        complete(game, winner: playerOne)
                    }
                }
                if let playerTwo = game.playerTwo {
                    Button(playerTwo.name) {
                        complete(game, winner: playerTwo)
                    }
                }
            }
        }
        .confirmationDialog("Discard this unfinished game?", isPresented: $showsDiscardConfirmation) {
            Button("Discard Game", role: .destructive) {
                if let unfinishedGame {
                    GameRepository.discard(unfinishedGame, in: modelContext)
                    displayedGameID = nil
                }
            }
        }
        .confirmationDialog("An unfinished game already exists", isPresented: $showsExistingGameConfirmation) {
            if let unfinishedGame {
                Button("Resume Game", systemImage: "play.fill") {
                    GameRepository.resume(unfinishedGame, in: modelContext)
                    displayedGameID = unfinishedGame.id
                }
                Button("Discard and Start New Game", role: .destructive) {
                    GameRepository.discard(unfinishedGame, in: modelContext)
                    showsSetup = true
                }
            }
        } message: {
            Text("Resume the existing game or discard it before setting up a new one.")
        }
    }

    private var unfinishedGame: GameRecord? {
        games.first(where: \.isUnfinished)
    }

    private var displayedGame: GameRecord? {
        games.first { $0.id == displayedGameID && $0.lifecycleState == .active }
    }

    private func startNewGame() {
        if unfinishedGame == nil {
            showsSetup = true
        } else {
            showsExistingGameConfirmation = true
        }
    }

    private func pause(_ game: GameRecord) {
        GameRepository.pause(game, in: modelContext)
        displayedGameID = nil
    }

    private func adjustScore(playerNumber: Int, amount: Int, game: GameRecord) {
        GameRepository.adjustScore(for: playerNumber, by: amount, game: game, in: modelContext)
        FeedbackController.scoreChanged(soundEnabled: soundEffectsEnabled, hapticsEnabled: hapticsEnabled)
        if let winner = GameRepository.automaticWinner(for: game) {
            complete(game, winner: winner)
        }
    }

    private func complete(_ game: GameRecord, winner: Player) {
        GameRepository.complete(game, winner: winner, in: modelContext)
        gameToCelebrate = game
    }
}
