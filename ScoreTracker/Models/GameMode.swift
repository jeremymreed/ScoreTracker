import Foundation

enum GameMode: String, CaseIterable, Codable {
    case openEnded = "Open Ended"
    case targetScore = "Target Score"
    case timedRounds = "Timed Rounds"
}

struct GameConfig {
    var player1Name: String = "Player 1"
    var player2Name: String = "Player 2"
    var mode: GameMode = .openEnded
    var targetScore: Int = 21
    var roundDuration: Int = 60
    var roundCount: Int = 3
}
