import Foundation
import SwiftData

@Model
final class GameRecord {
    var date: Date
    var modeRaw: String
    var player1Name: String
    var player2Name: String
    var player1FinalScore: Int
    var player2FinalScore: Int
    var winnerName: String?
    @Relationship(deleteRule: .cascade) var rounds: [RoundRecord] = []

    init(
        date: Date,
        mode: GameMode,
        player1Name: String,
        player2Name: String,
        player1FinalScore: Int,
        player2FinalScore: Int,
        winnerName: String?,
        rounds: [RoundRecord] = []
    ) {
        self.date = date
        self.modeRaw = mode.rawValue
        self.player1Name = player1Name
        self.player2Name = player2Name
        self.player1FinalScore = player1FinalScore
        self.player2FinalScore = player2FinalScore
        self.winnerName = winnerName
        self.rounds = rounds
    }

    var mode: GameMode {
        GameMode(rawValue: modeRaw) ?? .openEnded
    }
}
