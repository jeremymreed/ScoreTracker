//
//  PlayerScore.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import Foundation

struct PlayerScore {
    var name: String
    var score = 0

    var displayName: String {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.isEmpty ? "Player" : trimmedName
    }
}
