import SwiftData

enum AppSchema {
    /// Every model the database stores. Use this wherever a `ModelContainer` is created.
    static let models: [any PersistentModel.Type] = [Gift.self, Person.self, CustomOccasion.self]
}
