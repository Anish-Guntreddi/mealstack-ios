import Foundation
import SwiftData

enum Store {
    static var schema: Schema {
        Schema([Recipe.self, Ingredient.self, MealPlan.self, PantryItem.self])
    }

    static func makeContainer() -> ModelContainer {
        let schema = schema
        do {
            let config = ModelConfiguration("MealStack", schema: schema)
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: [config])
        }
    }

    static func makeInMemoryContainer() -> ModelContainer {
        let schema = schema
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try! ModelContainer(for: schema, configurations: [config])
    }
}
