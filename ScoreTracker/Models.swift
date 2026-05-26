//
//  Models.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import Foundation
import SwiftData

@Model
final class PlayerProfile {
    var name: String
    var lastUsedAt: Date

    init(name: String, lastUsedAt: Date = .now) {
        self.name = name
        self.lastUsedAt = lastUsedAt
    }
}

@Model
final class GameRecord {
    var playerOneName: String
    var playerTwoName: String
    var playerOneScore: Int
    var playerTwoScore: Int
    var targetScore: Int
    var winBy: Int
    var winnerName: String
    var startedAt: Date
    var endedAt: Date
    var durationSeconds: TimeInterval

    @Relationship(deleteRule: .cascade, inverse: \ScoreEvent.game)
    var events: [ScoreEvent]

    init(
        playerOneName: String,
        playerTwoName: String,
        playerOneScore: Int,
        playerTwoScore: Int,
        targetScore: Int,
        winBy: Int,
        winnerName: String,
        startedAt: Date,
        endedAt: Date,
        durationSeconds: TimeInterval,
        events: [ScoreEvent] = []
    ) {
        self.playerOneName = playerOneName
        self.playerTwoName = playerTwoName
        self.playerOneScore = playerOneScore
        self.playerTwoScore = playerTwoScore
        self.targetScore = targetScore
        self.winBy = winBy
        self.winnerName = winnerName
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.durationSeconds = durationSeconds
        self.events = events
    }
}

@Model
final class ScoreEvent {
    var playerIndex: Int
    var playerName: String
    var delta: Int
    var playerOneScore: Int
    var playerTwoScore: Int
    var occurredAt: Date
    var elapsedSeconds: TimeInterval
    var game: GameRecord?

    init(
        playerIndex: Int,
        playerName: String,
        delta: Int,
        playerOneScore: Int,
        playerTwoScore: Int,
        occurredAt: Date,
        elapsedSeconds: TimeInterval
    ) {
        self.playerIndex = playerIndex
        self.playerName = playerName
        self.delta = delta
        self.playerOneScore = playerOneScore
        self.playerTwoScore = playerTwoScore
        self.occurredAt = occurredAt
        self.elapsedSeconds = elapsedSeconds
    }
}

struct ScoreEventDraft: Identifiable {
    let id = UUID()
    let playerIndex: Int
    let playerName: String
    let delta: Int
    let playerOneScore: Int
    let playerTwoScore: Int
    let occurredAt: Date
    let elapsedSeconds: TimeInterval
}
