import Foundation

enum GameMode: String, CaseIterable, Hashable, Codable {
    case openEnded = "Open Ended"
    case targetScore = "Target Score"
    case timedRounds = "Timed Rounds"
}
