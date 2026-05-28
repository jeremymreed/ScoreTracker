import SwiftUI

struct SetupView: View {
    @Bindable var session: GameSession
    var onStart: () -> Void
    var onHistory: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Players") {
                    TextField("Player 1 Name", text: $session.player1Name)
                    TextField("Player 2 Name", text: $session.player2Name)
                }

                Section("Game Mode") {
                    Picker("Mode", selection: $session.gameMode) {
                        ForEach(GameMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if session.gameMode == .targetScore {
                    Section("Target Score") {
                        Stepper("Target: \(session.targetScore) points",
                                value: $session.targetScore, in: 5...500, step: 5)
                    }
                }

                if session.gameMode == .timedRounds {
                    Section("Timed Rounds") {
                        Stepper("Rounds: \(session.roundCount)",
                                value: $session.roundCount, in: 1...20)
                        Stepper(durationLabel,
                                value: $session.roundDuration, in: 10...600, step: 10)
                    }
                }
            }
            .navigationTitle("Score Tracker")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button {
                        onHistory()
                    } label: {
                        Label("History", systemImage: "clock")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start Game", action: onStart)
                        .disabled(session.player1Name.trimmingCharacters(in: .whitespaces).isEmpty ||
                                  session.player2Name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private var durationLabel: String {
        let d = session.roundDuration
        let m = d / 60
        let s = d % 60
        if m == 0 { return "Duration: \(s)s" }
        if s == 0 { return "Duration: \(m)m" }
        return "Duration: \(m)m \(s)s"
    }
}
