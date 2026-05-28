import SwiftUI

@Observable
final class GameSession {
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
    var winner: Int? = nil
    var isShowingRoundSummary = false
    var roundSummaryP1Gained = 0
    var roundSummaryP2Gained = 0

    private var player1ScoreAtRoundStart = 0
    private var player2ScoreAtRoundStart = 0
    private typealias RoundSnap = (number: Int, p1Gained: Int, p2Gained: Int, p1Total: Int, p2Total: Int)
    private var roundSnapshots: [RoundSnap] = []

    var isLastRound: Bool { currentRound >= roundCount }

    var winnerName: String? {
        switch winner {
        case 1: return player1Name
        case 2: return player2Name
        default: return nil
        }
    }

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
        let p1Gained = player1Score - player1ScoreAtRoundStart
        let p2Gained = player2Score - player2ScoreAtRoundStart
        roundSummaryP1Gained = p1Gained
        roundSummaryP2Gained = p2Gained
        roundSnapshots.append((currentRound, p1Gained, p2Gained, player1Score, player2Score))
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
        roundSnapshots = []
        isTimerRunning = (gameMode == .timedRounds)
    }

    func makeRecord() -> GameRecord {
        let rounds = roundSnapshots.map { snap in
            RoundRecord(roundNumber: snap.number,
                        player1Gained: snap.p1Gained,
                        player2Gained: snap.p2Gained,
                        player1Total: snap.p1Total,
                        player2Total: snap.p2Total)
        }
        return GameRecord(
            player1Name: player1Name,
            player2Name: player2Name,
            player1FinalScore: player1Score,
            player2FinalScore: player2Score,
            modeName: gameMode.rawValue,
            targetScore: targetScore,
            roundCount: roundCount,
            roundDuration: roundDuration,
            winnerName: winnerName,
            rounds: rounds
        )
    }
}
