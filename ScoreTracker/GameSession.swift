import SwiftUI

enum GameMode: String, CaseIterable, Hashable {
    case openEnded = "Open Ended"
    case targetScore = "Target Score"
    case timedRounds = "Timed Rounds"
}

@Observable
class GameSession {
    var player1Name = "Player 1"
    var player2Name = "Player 2"
    var player1Score = 0
    var player2Score = 0
    var gameMode: GameMode = .openEnded
    var targetScore = 100
    var roundDuration = 60
    var roundCount = 3
    var currentRound = 1
    var timeRemaining = 60
    var isTimerRunning = false
    var isGameOver = false
    var winner: Int? = nil  // 1 or 2, nil = tie

    var isShowingRoundSummary = false
    var roundSummaryP1Score = 0
    var roundSummaryP2Score = 0
    private var player1ScoreAtRoundStart = 0
    private var player2ScoreAtRoundStart = 0

    var isLastRound: Bool { currentRound >= roundCount }

    func addScore(player: Int, amount: Int) {
        guard !isGameOver else { return }
        if player == 1 { player1Score += amount }
        else { player2Score += amount }
        checkWin()
    }

    private func checkWin() {
        guard gameMode == .targetScore else { return }
        if player1Score >= targetScore && player2Score >= targetScore {
            endGame()
        } else if player1Score >= targetScore {
            isGameOver = true
            winner = 1
        } else if player2Score >= targetScore {
            isGameOver = true
            winner = 2
        }
    }

    func tickTimer() {
        guard isTimerRunning && !isGameOver else { return }
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            advanceRound()
        }
    }

    func advanceRound() {
        roundSummaryP1Score = player1Score - player1ScoreAtRoundStart
        roundSummaryP2Score = player2Score - player2ScoreAtRoundStart
        isTimerRunning = false
        isShowingRoundSummary = true
    }

    func startNextRound() {
        currentRound += 1
        timeRemaining = roundDuration
        player1ScoreAtRoundStart = player1Score
        player2ScoreAtRoundStart = player2Score
        isShowingRoundSummary = false
        isTimerRunning = true
    }

    func confirmEndFromRoundSummary() {
        isShowingRoundSummary = false
        endGame()
    }

    func endGame() {
        isTimerRunning = false
        isGameOver = true
        if player1Score > player2Score { winner = 1 }
        else if player2Score > player1Score { winner = 2 }
        else { winner = nil }
    }

    func start() {
        player1Score = 0
        player2Score = 0
        currentRound = 1
        timeRemaining = roundDuration
        isGameOver = false
        winner = nil
        isShowingRoundSummary = false
        player1ScoreAtRoundStart = 0
        player2ScoreAtRoundStart = 0
        isTimerRunning = (gameMode == .timedRounds)
    }
}
