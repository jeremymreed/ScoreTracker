import Foundation
import SwiftData

@Model
final class Player {
    var id: UUID = UUID()
    var name: String = ""
    var createdAt: Date = Date()
    @Relationship(inverse: \GameRecord.playerOne) var gamesAsPlayerOne: [GameRecord]? = []
    @Relationship(inverse: \GameRecord.playerTwo) var gamesAsPlayerTwo: [GameRecord]? = []
    @Relationship(inverse: \GameRecord.winner) var gamesWon: [GameRecord]? = []

    init(name: String) {
        self.name = name
    }
}
