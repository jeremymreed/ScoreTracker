import SwiftUI

struct ConfettiView: View {
    private let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink, .cyan]

    var body: some View {
        GeometryReader { geometry in
            ForEach(0..<80, id: \.self) { index in
                ConfettiPiece(
                    color: colors[index % colors.count],
                    screenWidth: geometry.size.width,
                    screenHeight: geometry.size.height
                )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct ConfettiPiece: View {
    let color: Color
    let screenWidth: CGFloat
    let screenHeight: CGFloat

    @State private var position: CGPoint = .zero
    @State private var opacity: Double = 1
    @State private var rotation: Double = 0
    @State private var started = false

    private let startX: CGFloat
    private let endX: CGFloat
    private let delay: Double
    private let duration: Double
    private let size: CGFloat
    private let endRotation: Double

    init(color: Color, screenWidth: CGFloat, screenHeight: CGFloat) {
        self.color = color
        self.screenWidth = screenWidth
        self.screenHeight = screenHeight
        startX = CGFloat.random(in: 0...screenWidth)
        endX = startX + CGFloat.random(in: -80...80)
        delay = Double.random(in: 0...1.2)
        duration = Double.random(in: 1.8...3.2)
        size = CGFloat.random(in: 6...12)
        endRotation = Double.random(in: 360...1080)
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: size, height: size)
            .position(position)
            .opacity(opacity)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                guard !started else { return }
                started = true
                position = CGPoint(x: startX, y: -size)
                withAnimation(.easeIn(duration: duration).delay(delay)) {
                    position = CGPoint(x: endX, y: screenHeight + size)
                    opacity = 0
                    rotation = endRotation
                }
            }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        ConfettiView()
    }
}
