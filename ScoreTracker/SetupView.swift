import SwiftUI

struct SetupView: View {
    @Bindable var session: GameSession
    var onStart: () -> Void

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
                        Stepper("Target: \(session.targetScore)", value: $session.targetScore, in: 10...1000, step: 10)
                    }
                }

                if session.gameMode == .timedRounds {
                    Section("Timed Rounds") {
                        Stepper("Rounds: \(session.roundCount)", value: $session.roundCount, in: 1...20)
                        Stepper("Duration: \(session.roundDuration)s", value: $session.roundDuration, in: 10...600, step: 10)
                    }
                }
            }
            .navigationTitle("New Game")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        session.start()
                        onStart()
                    }
                    .disabled(session.player1Name.isEmpty || session.player2Name.isEmpty)
                }
            }
        }
    }
}
