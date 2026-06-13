import Foundation
import SwiftData
import Testing
@testable import MealStack

struct GroceryEngineTests {

    // MARK: aggregation

    @Test func aggregateSumsMatchingNameAndUnit() {
        let items = GroceryEngine.aggregate([
            ("Spaghetti", 250, "g"),
            ("Spaghetti", 250, "g"),
        ])
        #expect(items.count == 1)
        #expect(items[0].quantity == 500)
        #expect(items[0].name == "Spaghetti")
    }

    @Test func aggregateIsCaseAndWhitespaceInsensitiveOnName() {
        let items = GroceryEngine.aggregate([
            ("Garlic", 2, "x"),
            ("garlic ", 3, "x"),
        ])
        #expect(items.count == 1)
        #expect(items[0].quantity == 5)
        // First-seen capitalization wins for display.
        #expect(items[0].name == "Garlic")
    }

    @Test func aggregateKeepsDifferentUnitsSeparate() {
        let items = GroceryEngine.aggregate([
            ("Milk", 150, "ml"),
            ("Milk", 1, "cup"),
        ])
        #expect(items.count == 2)
    }

    @Test func aggregateDropsEmptyNamesAndNonPositiveQuantities() {
        let items = GroceryEngine.aggregate([
            ("", 5, "g"),
            ("   ", 5, "g"),
            ("Flour", 0, "g"),
            ("Flour", -2, "g"),
            ("Flour", 100, "g"),
        ])
        #expect(items.count == 1)
        #expect(items[0].quantity == 100)
    }

    @Test func aggregateSortsByName() {
        let items = GroceryEngine.aggregate([
            ("Zucchini", 1, "x"),
            ("apple", 2, "x"),
            ("Milk", 1, "l"),
        ])
        #expect(items.map(\.name) == ["apple", "Milk", "Zucchini"])
    }

    // MARK: pantry subtraction

    private let list = GroceryEngine.aggregate([
        ("Spaghetti", 500, "g"),
        ("Olive oil", 4, "tbsp"),
        ("Eggs", 4, "x"),
    ])

    @Test func pantryFullyCoversItemDropsIt() {
        let result = GroceryEngine.subtractingPantry(list, pantry: [("Olive oil", 20, "tbsp")])
        #expect(!result.contains { $0.name == "Olive oil" })
        #expect(result.count == 2)
    }

    @Test func pantryPartiallyCoversItemKeepsRemainder() {
        let result = GroceryEngine.subtractingPantry(list, pantry: [("Spaghetti", 250, "g")])
        let spaghetti = result.first { $0.name == "Spaghetti" }
        #expect(spaghetti?.quantity == 250)
    }

    @Test func pantryDifferentUnitDoesNotApply() {
        let result = GroceryEngine.subtractingPantry(list, pantry: [("Eggs", 12, "g")])
        let eggs = result.first { $0.name == "Eggs" }
        #expect(eggs?.quantity == 4)
    }

    @Test func pantryMatchesCaseInsensitively() {
        let result = GroceryEngine.subtractingPantry(list, pantry: [("eggs", 2, "x")])
        let eggs = result.first { $0.name == "Eggs" }
        #expect(eggs?.quantity == 2)
    }

    @Test func pantryStockSharedAcrossDuplicatesIsNotDoubleCounted() {
        let needs = GroceryEngine.aggregate([
            ("Butter", 100, "g"),
            ("Butter", 100, "g"),
        ])
        // 150 g on hand vs 200 g needed → 50 g remains on the list.
        let result = GroceryEngine.subtractingPantry(needs, pantry: [("Butter", 150, "g")])
        #expect(result.first?.quantity == 50)
    }

    @Test func emptyPantryChangesNothing() {
        #expect(GroceryEngine.subtractingPantry(list, pantry: []) == list)
    }

    // MARK: display

    @Test func displayQuantityTrimsTrailingZero() {
        #expect(GroceryEngine.displayQuantity(2, unit: "x") == "2 x")
        #expect(GroceryEngine.displayQuantity(1.5, unit: "cup") == "1.5 cup")
        #expect(GroceryEngine.displayQuantity(250, unit: "g") == "250 g")
    }

    // MARK: end-to-end with seeded recipes

    @Test func seededWeekAggregatesAndSubtractsAsDocumented() throws {
        let container = Store.makeInMemoryContainer()
        let context = ModelContext(container)
        SeedData.seed(context: context)

        let plans = try context.fetch(FetchDescriptor<MealPlan>())
        let ingredients = plans
            .compactMap(\.recipe)
            .flatMap(\.ingredients)
            .map { (name: $0.name, quantity: $0.quantity, unit: $0.unit) }
        let aggregated = GroceryEngine.aggregate(ingredients)

        // Pasta planned twice → 500 g spaghetti before pantry.
        #expect(aggregated.first { $0.name == "Spaghetti" }?.quantity == 500)

        let pantry = try context.fetch(FetchDescriptor<PantryItem>())
            .map { (name: $0.name, quantity: $0.quantity, unit: $0.unit) }
        let final = GroceryEngine.subtractingPantry(aggregated, pantry: pantry)

        // 250 g in the pantry → 250 g left to buy.
        #expect(final.first { $0.name == "Spaghetti" }?.quantity == 250)
        // Olive oil fully covered by pantry stock.
        #expect(!final.contains { $0.name == "Olive oil" })
    }
}
