import SwiftUI

struct RoundSummaryOverlay: View {
    let session: GameSession

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Text("Round \(session.currentRound) Complete")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    RoundRow(name: session.player1Name,
                             gained: session.roundSummaryP1Gained,
                             total: session.player1Score)
                    Divider().overlay(Color.white.opacity(0.3))
                    RoundRow(name: session.player2Name,
                             gained: session.roundSummaryP2Gained,
                             total: session.player2Score)
                }
                .padding(20)
                .background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14))

                HStack(spacing: 16) {
                    if !session.isLastRound {
                        OverlayButton(title: "Start Round \(session.currentRound + 1)",
                                      color: .accentColor) {
                            session.startNextRound()
                        }
                    }
                    OverlayButton(title: session.isLastRound ? "See Results" : "End Game",
                                  color: session.isLastRound ? .accentColor : Color.gray.opacity(0.5)) {
                        session.confirmEndFromRoundSummary()
                    }
                }
            }
            .padding(40)
        }
    }
}

private struct RoundRow: View {
    let name: String
    let gained: Int
    let total: Int

    var body: some View {
        HStack {
            Text(name)
                .foregroundStyle(.white)
                .fontWeight(.medium)
            Spacer()
            Text(gained >= 0 ? "+\(gained)" : "\(gained)")
                .foregroundStyle(gained > 0 ? .green : (gained < 0 ? .red : Color.white.opacity(0.5)))
                .fontWeight(.semibold)
                .frame(width: 56, alignment: .trailing)
            Text("(\(total) total)")
                .foregroundStyle(.white.opacity(0.65))
                .frame(width: 90, alignment: .trailing)
        }
        .font(.title3)
    }
}

struct OverlayButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .background(color)
                .foregroundStyle(.white)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
