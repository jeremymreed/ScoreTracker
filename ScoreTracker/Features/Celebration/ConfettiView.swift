import SwiftUI

struct ConfettiView: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<80 {
                    let horizontal = CGFloat((index * 47) % 100) / 100 * size.width
                    let progress = (time * 0.25 + Double(index) * 0.071).truncatingRemainder(dividingBy: 1)
                    let vertical = CGFloat(progress) * size.height
                    let color = [Color.orange, .blue, .yellow, .pink, .green][index % 5]
                    context.fill(
                        Path(ellipseIn: CGRect(x: horizontal, y: vertical, width: 8, height: 8)),
                        with: .color(color)
                    )
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
