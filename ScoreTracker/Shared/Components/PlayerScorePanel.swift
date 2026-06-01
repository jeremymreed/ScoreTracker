import SwiftUI

struct PlayerScorePanel: View {
    let name: String
    let score: Int
    let tint: Color
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    var body: some View {
        VStack {
            Text(name)
                .font(.title)
                .bold()
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(score, format: .number)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .contentTransition(.numericText())
                .accessibilityLabel("\(name) score")
            GlassEffectContainer {
                HStack {
                    Button("Subtract point", systemImage: "minus", action: onDecrement)
                        .buttonStyle(.glass)
                        .labelStyle(.iconOnly)
                        .accessibilityLabel("Subtract one point from \(name)")
                    Button("Add point", systemImage: "plus", action: onIncrement)
                        .buttonStyle(.glass(.regular.tint(tint)))
                        .labelStyle(.iconOnly)
                        .accessibilityLabel("Add one point to \(name)")
                }
                .controlSize(.extraLarge)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .glassEffect(.regular, in: .rect(cornerRadius: 8))
    }
}
