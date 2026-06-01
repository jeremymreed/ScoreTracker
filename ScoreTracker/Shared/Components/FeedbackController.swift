import Foundation

#if os(iOS)
import AudioToolbox
import UIKit
#elseif os(macOS)
import AppKit
#endif

@MainActor
enum FeedbackController {
    static func scoreChanged(soundEnabled: Bool, hapticsEnabled: Bool) {
#if os(iOS)
        if soundEnabled {
            AudioServicesPlaySystemSound(1104)
        }
        if hapticsEnabled {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
#elseif os(macOS)
        if soundEnabled {
            NSSound.beep()
        }
#endif
    }
}
