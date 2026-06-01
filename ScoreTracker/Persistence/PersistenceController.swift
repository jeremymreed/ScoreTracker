import Foundation
import SwiftData

enum PersistenceController {
    static let cloudKitContainerIdentifier = "iCloud.com.thetechforest.ScoreTracker"

    static func makeContainer() -> ModelContainer {
        let schema = Schema([
            Player.self,
            GameRecord.self,
        ])
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            let previewConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return makeContainer(schema: schema, configuration: previewConfiguration)
        }

        let configuration = ModelConfiguration(
            schema: schema,
            cloudKitDatabase: .private(cloudKitContainerIdentifier)
        )
        return makeContainer(schema: schema, configuration: configuration)
    }

    private static func makeContainer(schema: Schema, configuration: ModelConfiguration) -> ModelContainer {
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Unable to create the model container: \(error.localizedDescription)")
        }
    }
}
