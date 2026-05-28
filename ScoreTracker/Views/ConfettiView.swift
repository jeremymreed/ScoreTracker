import SwiftUI

private struct ConfettiPiece {
    let startXFraction: Double
    let startY: Double
    let vx: Double
    let vy: Double
    let gravity: Double
    let rotation: Double
    let rotationSpeed: Double
    let color: Color
    let width: Double
    let height: Double
    let delay: Double

    static let palette: [Color] = [
        .red, .orange, .yellow, .green, .blue, .purple, .pink, .cyan, .mint
    ]

    static func generate(count: Int) -> [ConfettiPiece] {
        (0..<count).map { i in
            ConfettiPiece(
                startXFraction: Double.random(in: 0...1),
                startY: Double.random(in: -60...(-5)),
                vx: Double.random(in: -80...80),
                vy: Double.random(in: 40...160),
                gravity: Double.random(in: 80...140),
                rotation: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: -6...6),
                color: palette.randomElement()!,
                width: Double.random(in: 8...16),
                height: Double.random(in: 5...9),
                delay: Double(i % 25) * 0.03
            )
        }
    }
}

struct ConfettiView: View {
    private let pieces: [ConfettiPiece]
    private let startDate = Date()

    init(count: Int = 140) {
        pieces = ConfettiPiece.generate(count: count)
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                let elapsed = timeline.date.timeIntervalSince(startDate)
                for piece in pieces {
                    let t = elapsed - piece.delay
                    guard t > 0 else { continue }

                    let x = size.width * piece.startXFraction + piece.vx * t
                    let y = piece.startY + piece.vy * t + 0.5 * piece.gravity * t * t
                    guard y < size.height + 40 else { continue }

                    let alpha = min(1.0, t * 4) * max(0.0, 1.0 - max(0.0, t - 1.5) * 0.25)
                    guard alpha > 0.01 else { continue }

                    let angle = piece.rotation + piece.rotationSpeed * t
                    let rect = CGRect(x: -piece.width / 2, y: -piece.height / 2,
                                     width: piece.width, height: piece.height)
                    let transform = CGAffineTransform(translationX: x, y: y).rotated(by: angle)
                    ctx.fill(Path(rect).applying(transform), with: .color(piece.color.opacity(alpha)))
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}
