//
//  Scorekeeper.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import Observation

@Observable
final class Scorekeeper {
    var firstPlayer = PlayerScore(name: "Player 1")
    var secondPlayer = PlayerScore(name: "Player 2")

    func incrementFirstPlayer() {
        firstPlayer.score += 1
    }

    func decrementFirstPlayer() {
        firstPlayer.score = max(0, firstPlayer.score - 1)
    }

    func incrementSecondPlayer() {
        secondPlayer.score += 1
    }

    func decrementSecondPlayer() {
        secondPlayer.score = max(0, secondPlayer.score - 1)
    }

    func resetScores() {
        firstPlayer.score = 0
        secondPlayer.score = 0
    }
}
