import Foundation
import SwiftData

@Model
final class GameRecord {
    var id: UUID = UUID()
    var playerOne: Player?
    var playerTwo: Player?
    var winner: Player?
    var playerOneNameSnapshot: String = ""
    var playerTwoNameSnapshot: String = ""
    var winnerNameSnapshot: String = ""
    var playerOneScore: Int = 0
    var playerTwoScore: Int = 0
    var targetScore: Int?
    var lifecycleStateRawValue: String = GameLifecycleState.active.rawValue
    var createdAt: Date = Date()
    var completedAt: Date?

    var lifecycleState: GameLifecycleState {
        get { GameLifecycleState(rawValue: lifecycleStateRawValue) ?? .active }
        set { lifecycleStateRawValue = newValue.rawValue }
    }

    var isUnfinished: Bool {
        lifecycleState != .completed
    }

    init(playerOne: Player, playerTwo: Player, targetScore: Int?) {
        self.playerOne = playerOne
        self.playerTwo = playerTwo
        self.playerOneNameSnapshot = playerOne.name
        self.playerTwoNameSnapshot = playerTwo.name
        self.targetScore = targetScore
    }
}
