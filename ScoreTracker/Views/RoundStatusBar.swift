import SwiftUI

struct RoundStatusBar: View {
    let session: GameSession

    private var timerColor: Color {
        if session.timeRemaining <= 5 { return .red }
        if session.timeRemaining <= 10 { return .orange }
        return .primary
    }

    var body: some View {
        HStack {
            Label("Round \(session.currentRound) of \(session.roundCount)", systemImage: "flag.fill")
                .font(.headline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(timeString)
                .font(.system(.title2, design: .monospaced).bold())
                .foregroundStyle(timerColor)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.2), value: session.timeRemaining)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 8)
    }

    private var timeString: String {
        String(format: "%d:%02d", session.timeRemaining / 60, session.timeRemaining % 60)
    }
}
