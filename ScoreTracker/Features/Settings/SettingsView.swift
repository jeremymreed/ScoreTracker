import SwiftUI

struct SettingsView: View {
    @AppStorage("appearancePreference") private var appearancePreference = AppearancePreference.system.rawValue
    @AppStorage("soundEffectsEnabled") private var soundEffectsEnabled = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Appearance", selection: $appearancePreference) {
                        ForEach(AppearancePreference.allCases) { preference in
                            Text(preference.title).tag(preference.rawValue)
                        }
                    }
                }
                Section("Feedback") {
                    Toggle("Sound effects", isOn: $soundEffectsEnabled)
#if os(iOS)
                    Toggle("Haptics", isOn: $hapticsEnabled)
#endif
                }
            }
            .navigationTitle("Settings")
        }
    }
}
