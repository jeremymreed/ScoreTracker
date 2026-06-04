import SwiftUI
import SwiftData

@Observable
@MainActor
final class GameSession {
    var player1Name: String
    var player2Name: String
    var player1Score: Int = 0
    var player2Score: Int = 0
    let config: GameConfig
    var currentRound: Int = 1
    var timeRemaining: Int
    var isTimerRunning: Bool = false
    var gameOver: Bool = false
    var winner: String?
    var showRoundEndDialog: Bool = false
    private(set) var roundHistory: [(p1: Int, p2: Int)] = []

    private var timerTask: Task<Void, Never>?

    init(config: GameConfig) {
        self.config = config
        self.player1Name = config.player1Name
        self.player2Name = config.player2Name
        self.timeRemaining = config.roundDuration
    }

    func startGame() {
        guard config.mode == .timedRounds, !isTimerRunning, !showRoundEndDialog else { return }
        startRoundTimer()
    }

    func addScore(toPlayer player: Int, amount: Int) {
        guard !gameOver, !showRoundEndDialog else { return }
        if player == 1 {
            player1Score += amount
        } else {
            player2Score += amount
        }
        if config.mode == .targetScore {
            checkTargetScore()
        }
    }

    func declareWinnerFromScores() {
        if player1Score > player2Score {
            endGame(winner: player1Name)
        } else if player2Score > player1Score {
            endGame(winner: player2Name)
        } else {
            endGame(winner: nil)
        }
    }

    func endGame(winner: String?) {
        timerTask?.cancel()
        isTimerRunning = false
        gameOver = true
        self.winner = winner
    }

    func startNextRound() {
        showRoundEndDialog = false
        currentRound += 1
        timeRemaining = config.roundDuration
        startRoundTimer()
    }

    func cancel() {
        timerTask?.cancel()
        isTimerRunning = false
    }

    func saveGame(context: ModelContext) {
        let roundRecords = roundHistory.enumerated().map { index, round in
            RoundRecord(roundNumber: index + 1, player1Score: round.p1, player2Score: round.p2)
        }
        let record = GameRecord(
            date: .now,
            mode: config.mode,
            player1Name: player1Name,
            player2Name: player2Name,
            player1FinalScore: player1Score,
            player2FinalScore: player2Score,
            winnerName: winner,
            rounds: roundRecords
        )
        context.insert(record)
    }

    private func checkTargetScore() {
        if player1Score >= config.targetScore {
            endGame(winner: player1Name)
        } else if player2Score >= config.targetScore {
            endGame(winner: player2Name)
        }
    }

    private func startRoundTimer() {
        isTimerRunning = true
        timerTask?.cancel()
        timerTask = Task {
            while timeRemaining > 0, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                timeRemaining -= 1
            }
            guard !Task.isCancelled else { return }
            roundExpired()
        }
    }

    private func roundExpired() {
        isTimerRunning = false
        roundHistory.append((p1: player1Score, p2: player2Score))
        showRoundEndDialog = true
    }
}
