import Foundation
import SwiftData

/// Fixed unit set, deliberately simple for v1 (no cross-unit conversion;
/// ingredients only merge when name AND unit match).
enum IngredientUnit: String, CaseIterable, Identifiable {
    case piece = "x"
    case gram = "g"
    case kilogram = "kg"
    case milliliter = "ml"
    case liter = "l"
    case tablespoon = "tbsp"
    case teaspoon = "tsp"
    case cup = "cup"

    var id: String { rawValue }
}

enum MealType: String, CaseIterable, Identifiable {
    case breakfast
    case lunch
    case dinner

    var id: String { rawValue }

    var label: String { rawValue.capitalized }

    /// Default reminder time (hour, minute).
    var reminderTime: (hour: Int, minute: Int) {
        switch self {
        case .breakfast: (8, 0)
        case .lunch: (11, 30)
        case .dinner: (17, 0)
        }
    }
}

@Model
final class Recipe {
    @Attribute(.unique) var uuid: UUID
    var name: String
    var summary: String
    var servings: Int
    var steps: [String]
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Ingredient.recipe)
    var ingredients: [Ingredient] = []

    @Relationship(deleteRule: .cascade, inverse: \MealPlan.recipe)
    var plans: [MealPlan] = []

    init(name: String, summary: String = "", servings: Int = 2, steps: [String] = [], createdAt: Date = .now) {
        self.uuid = UUID()
        self.name = name
        self.summary = summary
        self.servings = servings
        self.steps = steps
        self.createdAt = createdAt
    }

    var sortedIngredients: [Ingredient] {
        ingredients.sorted { $0.sortOrder < $1.sortOrder }
    }
}

@Model
final class Ingredient {
    var name: String
    var quantity: Double
    /// IngredientUnit rawValue.
    var unit: String
    var sortOrder: Int
    var recipe: Recipe?

    init(name: String, quantity: Double, unit: String, sortOrder: Int = 0) {
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.sortOrder = sortOrder
    }
}

@Model
final class MealPlan {
    @Attribute(.unique) var uuid: UUID
    /// Start of day for the planned date.
    var date: Date
    /// MealType rawValue.
    var mealType: String
    var recipe: Recipe?

    init(date: Date, mealType: MealType) {
        self.uuid = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.mealType = mealType.rawValue
    }

    var type: MealType {
        MealType(rawValue: mealType) ?? .dinner
    }
}

@Model
final class PantryItem {
    var name: String
    var quantity: Double
    /// IngredientUnit rawValue.
    var unit: String

    init(name: String, quantity: Double, unit: String) {
        self.name = name
        self.quantity = quantity
        self.unit = unit
    }
}
