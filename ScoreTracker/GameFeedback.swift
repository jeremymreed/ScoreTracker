//
//  GameFeedback.swift
//  ScoreTracker
//
//  Created by Jeremy M. Reed on 5/25/26.
//

import AudioToolbox
import Foundation

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

enum GameFeedback {
    static func scoreChanged() {
        playScoreSound()

        #if os(iOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #elseif os(macOS)
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        #endif
    }

    static func winner() {
        AudioServicesPlaySystemSound(1025)

        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #elseif os(macOS)
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        #endif
    }

    private static func playScoreSound() {
        AudioServicesPlaySystemSound(1104)
    }
}
