import Foundation
import SwiftData

/// Seeds six recipes, a planned week, and pantry stock that overlaps the plan so
/// the grocery list demonstrates aggregation AND pantry subtraction on first launch.
enum SeedData {
    static let seededKey = "didSeedSampleData"

    @discardableResult
    static func seedIfNeeded(context: ModelContext, defaults: UserDefaults = .standard) -> Bool {
        guard !defaults.bool(forKey: seededKey) else { return false }
        let existing = (try? context.fetchCount(FetchDescriptor<Recipe>())) ?? 0
        guard existing == 0 else {
            defaults.set(true, forKey: seededKey)
            return false
        }
        seed(context: context)
        defaults.set(true, forKey: seededKey)
        return true
    }

    private static func makeRecipe(
        _ name: String,
        summary: String,
        servings: Int,
        ingredients: [(String, Double, IngredientUnit)],
        steps: [String],
        context: ModelContext
    ) -> Recipe {
        let recipe = Recipe(name: name, summary: summary, servings: servings, steps: steps)
        context.insert(recipe)
        for (order, item) in ingredients.enumerated() {
            let ingredient = Ingredient(
                name: item.0, quantity: item.1, unit: item.2.rawValue, sortOrder: order
            )
            ingredient.recipe = recipe
            context.insert(ingredient)
        }
        return recipe
    }

    static func seed(context: ModelContext) {
        let pasta = makeRecipe(
            "Weeknight Tomato Pasta",
            summary: "Pantry staples, one pot, twenty minutes.",
            servings: 2,
            ingredients: [
                ("Spaghetti", 250, .gram),
                ("Crushed tomatoes", 400, .gram),
                ("Garlic", 3, .piece),
                ("Olive oil", 2, .tablespoon),
                ("Parmesan", 40, .gram),
            ],
            steps: [
                "Boil salted water and cook the spaghetti one minute shy of the package time.",
                "Meanwhile, warm the olive oil and sizzle the sliced garlic until fragrant.",
                "Add crushed tomatoes, season, and simmer five minutes.",
                "Toss the pasta with the sauce and a splash of pasta water.",
                "Plate and shower with grated parmesan.",
            ],
            context: context
        )

        let stirFry = makeRecipe(
            "Chicken Veggie Stir-Fry",
            summary: "Hot pan, fast dinner, any vegetables welcome.",
            servings: 2,
            ingredients: [
                ("Chicken thighs", 400, .gram),
                ("Broccoli", 1, .piece),
                ("Bell pepper", 1, .piece),
                ("Garlic", 2, .piece),
                ("Soy sauce", 3, .tablespoon),
                ("Rice", 1.5, .cup),
            ],
            steps: [
                "Start the rice first — it takes the longest.",
                "Cut chicken into bite-size pieces and sear hard in a hot pan.",
                "Add broccoli florets and sliced pepper; keep everything moving.",
                "Add garlic, then soy sauce; toss thirty seconds.",
                "Serve over rice.",
            ],
            context: context
        )

        let shakshuka = makeRecipe(
            "Shakshuka",
            summary: "Eggs poached in spiced tomatoes. Breakfast or dinner.",
            servings: 2,
            ingredients: [
                ("Crushed tomatoes", 400, .gram),
                ("Eggs", 4, .piece),
                ("Onion", 1, .piece),
                ("Garlic", 2, .piece),
                ("Cumin", 1, .teaspoon),
                ("Olive oil", 2, .tablespoon),
            ],
            steps: [
                "Soften diced onion in olive oil, then add garlic and cumin.",
                "Pour in the tomatoes and simmer until slightly thickened.",
                "Make four wells and crack an egg into each.",
                "Cover and cook until the whites set but yolks stay soft.",
                "Eat straight from the pan with bread.",
            ],
            context: context
        )

        let oats = makeRecipe(
            "Overnight Oats",
            summary: "Five minutes tonight, breakfast done tomorrow.",
            servings: 1,
            ingredients: [
                ("Rolled oats", 0.5, .cup),
                ("Milk", 150, .milliliter),
                ("Honey", 1, .tablespoon),
                ("Banana", 1, .piece),
            ],
            steps: [
                "Stir oats, milk, and honey in a jar.",
                "Refrigerate overnight.",
                "Top with sliced banana in the morning.",
            ],
            context: context
        )

        let tacos = makeRecipe(
            "Black Bean Tacos",
            summary: "Meatless, fifteen minutes, very forgiving.",
            servings: 2,
            ingredients: [
                ("Black beans", 400, .gram),
                ("Tortillas", 6, .piece),
                ("Onion", 1, .piece),
                ("Cumin", 1, .teaspoon),
                ("Cheddar", 80, .gram),
                ("Lime", 1, .piece),
            ],
            steps: [
                "Soften diced onion, then add beans and cumin with a splash of water.",
                "Mash half the beans; keep the rest whole.",
                "Warm tortillas in a dry pan.",
                "Fill, top with cheddar, finish with lime.",
            ],
            context: context
        )

        let salad = makeRecipe(
            "Big Lunch Salad",
            summary: "Crunchy, fast, endlessly variable.",
            servings: 1,
            ingredients: [
                ("Mixed greens", 100, .gram),
                ("Chickpeas", 200, .gram),
                ("Bell pepper", 1, .piece),
                ("Olive oil", 1, .tablespoon),
                ("Lemon", 0.5, .piece),
            ],
            steps: [
                "Rinse the chickpeas and chop the pepper.",
                "Toss everything with olive oil, lemon, salt, and pepper.",
            ],
            context: context
        )

        // Plan the next 5 days (today + 4). Repeats demonstrate aggregation:
        // pasta twice → 500 g spaghetti; shakshuka + tacos share onions/cumin.
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let plans: [(Int, MealType, Recipe)] = [
            (0, .breakfast, oats),
            (0, .dinner, pasta),
            (1, .lunch, salad),
            (1, .dinner, stirFry),
            (2, .breakfast, shakshuka),
            (2, .dinner, tacos),
            (3, .dinner, pasta),
            (4, .breakfast, oats),
            (4, .lunch, salad),
        ]
        for (offset, type, recipe) in plans {
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let plan = MealPlan(date: date, mealType: type)
            plan.recipe = recipe
            context.insert(plan)
        }

        // Pantry overlaps the plan so subtraction is visible:
        // olive oil fully covered, spaghetti partially (500 needed, 250 on hand).
        let pantry: [(String, Double, IngredientUnit)] = [
            ("Olive oil", 20, .tablespoon),
            ("Spaghetti", 250, .gram),
            ("Rice", 3, .cup),
            ("Cumin", 5, .teaspoon),
            ("Honey", 10, .tablespoon),
        ]
        for (name, quantity, unit) in pantry {
            context.insert(PantryItem(name: name, quantity: quantity, unit: unit.rawValue))
        }

        try? context.save()
    }
}
