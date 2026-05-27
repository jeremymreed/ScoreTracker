//
//  ContentView.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import SwiftUI

struct ContentView: View {
    @State private var session = GameSession()
    @State private var isGameStarted = false

    var body: some View {
        if isGameStarted {
            GameView(session: session, onNewGame: { isGameStarted = false })
        } else {
            SetupView(session: session, onStart: { isGameStarted = true })
        }
    }
}

#Preview {
    ContentView()
}
