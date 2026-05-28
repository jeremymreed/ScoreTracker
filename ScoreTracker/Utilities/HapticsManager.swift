import AppKit

enum HapticsManager {
    static func playWin() {
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
    }
}
