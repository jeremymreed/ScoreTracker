import SwiftData
import SwiftUI

struct AppRootView: View {
    @AppStorage("appearancePreference") private var appearancePreference = AppearancePreference.system.rawValue
    @State private var selectedTab: AppTab = .scoreboard

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Scoreboard", systemImage: "rectangle.split.2x1", value: .scoreboard) {
                ScoreboardContainerView(selectedTab: $selectedTab)
            }
            Tab("History", systemImage: "clock.arrow.circlepath", value: .history) {
                HistoryListView()
            }
            Tab("Players", systemImage: "person.2", value: .players) {
                PlayerListView()
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .preferredColorScheme(AppearancePreference(rawValue: appearancePreference)?.colorScheme)
    }
}

#Preview {
    AppRootView()
        .modelContainer(for: [Player.self, GameRecord.self], inMemory: true)
}
