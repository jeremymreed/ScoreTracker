import SwiftUI

struct SetupView: View {
    @State private var config = GameConfig()
    @State private var gameStarted = false

    var canStart: Bool {
        !config.player1Name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !config.player2Name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Players") {
                    TextField("Player 1", text: $config.player1Name)
                    TextField("Player 2", text: $config.player2Name)
                }

                Section("Game Mode") {
                    Picker("Mode", selection: $config.mode) {
                        ForEach(GameMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                if config.mode == .targetScore {
                    Section("Target Score") {
                        Stepper(
                            "Win at \(config.targetScore) points",
                            value: $config.targetScore,
                            in: 5...500,
                            step: 5
                        )
                    }
                }

                if config.mode == .timedRounds {
                    Section("Timed Rounds") {
                        Stepper(
                            "\(config.roundCount) \(config.roundCount == 1 ? "round" : "rounds")",
                            value: $config.roundCount,
                            in: 1...20
                        )
                        Stepper(
                            "\(config.roundDuration)s per round",
                            value: $config.roundDuration,
                            in: 10...300,
                            step: 10
                        )
                    }
                }
            }
            .navigationTitle("New Game")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        gameStarted = true
                    }
                    .disabled(!canStart)
                }
            }
            .navigationDestination(isPresented: $gameStarted) {
                GameView(config: config)
            }
        }
    }
}

#Preview {
    SetupView()
}
