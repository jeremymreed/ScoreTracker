import Foundation
import SwiftData

@Model
final class RoundRecord {
    var roundNumber: Int
    var player1Score: Int
    var player2Score: Int
    var game: GameRecord?

    init(roundNumber: Int, player1Score: Int, player2Score: Int) {
        self.roundNumber = roundNumber
        self.player1Score = player1Score
        self.player2Score = player2Score
    }
}
