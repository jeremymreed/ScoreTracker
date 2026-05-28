import CoreHaptics

enum HapticsManager {
    private static var engine: CHHapticEngine?

    static func playWin() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            if engine == nil {
                engine = try CHHapticEngine()
                engine?.resetHandler = { try? engine?.start() }
                try engine?.start()
            }
            guard let engine else { return }

            // Two sharp thumps, then a fading celebratory roll
            let events: [CHHapticEvent] = [
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 1.0),
                        .init(parameterID: .hapticSharpness, value: 0.8)
                    ],
                    relativeTime: 0
                ),
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.75),
                        .init(parameterID: .hapticSharpness, value: 0.5)
                    ],
                    relativeTime: 0.13
                ),
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: 0.5),
                        .init(parameterID: .hapticSharpness, value: 0.1)
                    ],
                    relativeTime: 0.30,
                    duration: 0.65
                )
            ]

            let fadeOut = CHHapticParameterCurve(
                parameterID: .hapticIntensityControl,
                controlPoints: [
                    .init(relativeTime: 0,    value: 1.0),
                    .init(relativeTime: 0.65, value: 0.0)
                ],
                relativeTime: 0.30
            )

            let pattern = try CHHapticPattern(events: events, parameterCurves: [fadeOut])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            engine = nil
        }
    }
}
