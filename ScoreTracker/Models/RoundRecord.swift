import Foundation
import SwiftData

@Model
final class RoundRecord {
    var roundNumber: Int
    var player1Gained: Int
    var player2Gained: Int
    var player1Total: Int
    var player2Total: Int

    init(roundNumber: Int, player1Gained: Int, player2Gained: Int,
         player1Total: Int, player2Total: Int) {
        self.roundNumber = roundNumber
        self.player1Gained = player1Gained
        self.player2Gained = player2Gained
        self.player1Total = player1Total
        self.player2Total = player2Total
    }
}
