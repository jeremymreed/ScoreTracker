import Foundation
import SwiftData

@MainActor
enum GameRepository {
    static func createPlayer(named name: String, in context: ModelContext) -> Player {
        let player = Player(name: name.trimmingCharacters(in: .whitespacesAndNewlines))
        context.insert(player)
        save(context)
        return player
    }

    static func startGame(
        playerOne: Player,
        playerTwo: Player,
        targetScore: Int?,
        existingGames: [GameRecord],
        in context: ModelContext
    ) -> GameRecord {
        for game in existingGames where game.isUnfinished {
            context.delete(game)
        }

        let game = GameRecord(playerOne: playerOne, playerTwo: playerTwo, targetScore: targetScore)
        context.insert(game)
        save(context)
        return game
    }

    static func adjustScore(for playerNumber: Int, by amount: Int, game: GameRecord, in context: ModelContext) {
        if playerNumber == 1 {
            game.playerOneScore += amount
        } else {
            game.playerTwoScore += amount
        }
        save(context)
    }

    static func automaticWinner(for game: GameRecord) -> Player? {
        guard let targetScore = game.targetScore else {
            return nil
        }
        if game.playerOneScore == targetScore {
            return game.playerOne
        }
        if game.playerTwoScore == targetScore {
            return game.playerTwo
        }
        return nil
    }

    static func complete(_ game: GameRecord, winner: Player, in context: ModelContext) {
        game.winner = winner
        game.winnerNameSnapshot = winner.name
        game.lifecycleState = .completed
        game.completedAt = .now
        save(context)
    }

    static func pause(_ game: GameRecord, in context: ModelContext) {
        game.lifecycleState = .paused
        save(context)
    }

    static func resume(_ game: GameRecord, in context: ModelContext) {
        game.lifecycleState = .active
        save(context)
    }

    static func discard(_ game: GameRecord, in context: ModelContext) {
        context.delete(game)
        save(context)
    }

    static func delete(_ game: GameRecord, in context: ModelContext) {
        context.delete(game)
        save(context)
    }

    static func delete(_ player: Player, games: [GameRecord], in context: ModelContext) -> Bool {
        guard games.contains(where: { $0.playerOne?.id == player.id || $0.playerTwo?.id == player.id }) == false else {
            return false
        }
        context.delete(player)
        save(context)
        return true
    }

    static func wins(for player: Player, games: [GameRecord]) -> Int {
        games.count { $0.lifecycleState == .completed && $0.winner?.id == player.id }
    }

    static func losses(for player: Player, games: [GameRecord]) -> Int {
        games.count {
            $0.lifecycleState == .completed
                && ($0.playerOne?.id == player.id || $0.playerTwo?.id == player.id)
                && $0.winner?.id != player.id
        }
    }

    static func save(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            assertionFailure("Unable to save data: \(error.localizedDescription)")
        }
    }
}
