import SwiftUI

struct RoundInfoBar: View {
    let currentRound: Int
    let totalRounds: Int
    let timeRemaining: Int

    var body: some View {
        HStack {
            Text("Round \(currentRound) of \(totalRounds)")
                .bold()
            Spacer()
            Text(Duration.seconds(timeRemaining), format: .time(pattern: .minuteSecond))
                .monospacedDigit()
                .foregroundStyle(timeRemaining <= 10 ? .red : .primary)
                .bold()
                .contentTransition(.numericText())
                .animation(.linear(duration: 0.2), value: timeRemaining)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

#Preview {
    RoundInfoBar(currentRound: 2, totalRounds: 3, timeRemaining: 8)
}
