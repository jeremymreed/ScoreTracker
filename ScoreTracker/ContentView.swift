//
//  ContentView.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var session = GameSession()
    @State private var isGameStarted = false
    @State private var showHistory = false

    var body: some View {
        if showHistory {
            HistoryView(onBack: { showHistory = false })
        } else if isGameStarted {
            GameView(
                session: session,
                onPlayAgain: playAgain,
                onNewGame: newGame
            )
        } else {
            SetupView(session: session, onStart: startGame, onHistory: { showHistory = true })
        }
    }

    private func startGame() {
        session.start()
        isGameStarted = true
    }

    private func playAgain() {
        saveIfCompleted()
        session.start()
    }

    private func newGame() {
        saveIfCompleted()
        session = GameSession()
        isGameStarted = false
    }

    private func saveIfCompleted() {
        guard session.isGameOver else { return }
        let record = session.makeRecord()
        for round in record.rounds {
            modelContext.insert(round)
        }
        modelContext.insert(record)
        try? modelContext.save()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [GameRecord.self, RoundRecord.self], inMemory: true)
}
