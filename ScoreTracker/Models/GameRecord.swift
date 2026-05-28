import Foundation
import SwiftData

@Model
final class GameRecord {
    var date: Date
    var player1Name: String
    var player2Name: String
    var player1FinalScore: Int
    var player2FinalScore: Int
    var modeName: String
    var targetScore: Int
    var roundCount: Int
    var roundDuration: Int
    var winnerName: String?
    @Relationship(deleteRule: .cascade) var rounds: [RoundRecord] = []

    var mode: GameMode { GameMode(rawValue: modeName) ?? .openEnded }

    init(date: Date = .now,
         player1Name: String,
         player2Name: String,
         player1FinalScore: Int,
         player2FinalScore: Int,
         modeName: String,
         targetScore: Int,
         roundCount: Int,
         roundDuration: Int,
         winnerName: String?,
         rounds: [RoundRecord] = []) {
        self.date = date
        self.player1Name = player1Name
        self.player2Name = player2Name
        self.player1FinalScore = player1FinalScore
        self.player2FinalScore = player2FinalScore
        self.modeName = modeName
        self.targetScore = targetScore
        self.roundCount = roundCount
        self.roundDuration = roundDuration
        self.winnerName = winnerName
        self.rounds = rounds
    }
}
