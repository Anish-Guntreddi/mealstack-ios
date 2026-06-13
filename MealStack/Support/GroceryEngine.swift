import Foundation

/// One line on the grocery list. `key` is the merge identity: lowercased,
/// whitespace-trimmed name + unit. Display keeps the first-seen capitalization.
struct GroceryItem: Equatable, Identifiable {
    let key: String
    let name: String
    let unit: String
    var quantity: Double

    var id: String { key }
}

/// The tested core of MealStack: aggregate ingredients across planned meals
/// (dedupe by name+unit, sum quantities) and subtract pantry stock.
enum GroceryEngine {

    static func key(name: String, unit: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            + "|" + unit.trimmingCharacters(in: .whitespaces).lowercased()
    }

    /// Dedupes and sums. Items merge only when name (case-insensitive) AND unit
    /// match — no cross-unit conversion in v1. Result sorted by name then unit.
    static func aggregate(
        _ ingredients: [(name: String, quantity: Double, unit: String)]
    ) -> [GroceryItem] {
        var items: [String: GroceryItem] = [:]
        for ingredient in ingredients {
            let trimmedName = ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedName.isEmpty, ingredient.quantity > 0 else { continue }
            let itemKey = key(name: trimmedName, unit: ingredient.unit)
            if var existing = items[itemKey] {
                existing.quantity += ingredient.quantity
                items[itemKey] = existing
            } else {
                items[itemKey] = GroceryItem(
                    key: itemKey,
                    name: trimmedName,
                    unit: ingredient.unit,
                    quantity: ingredient.quantity
                )
            }
        }
        return items.values.sorted {
            ($0.name.lowercased(), $0.unit) < ($1.name.lowercased(), $1.unit)
        }
    }

    /// Subtracts pantry stock from the aggregated list. Fully covered items are
    /// dropped; partially covered items keep the remainder.
    static func subtractingPantry(
        _ items: [GroceryItem],
        pantry: [(name: String, quantity: Double, unit: String)]
    ) -> [GroceryItem] {
        var stock: [String: Double] = [:]
        for entry in pantry where entry.quantity > 0 {
            stock[key(name: entry.name, unit: entry.unit), default: 0] += entry.quantity
        }
        var result: [GroceryItem] = []
        for var item in items {
            if let available = stock[item.key] {
                let used = min(available, item.quantity)
                item.quantity -= used
                stock[item.key] = available - used
            }
            if item.quantity > 0.0001 {
                result.append(item)
            }
        }
        return result
    }

    /// "2 x", "250 g", "1.5 cup" — trims trailing ".0".
    static func displayQuantity(_ quantity: Double, unit: String) -> String {
        let number: String
        if quantity.truncatingRemainder(dividingBy: 1) == 0 {
            number = String(Int(quantity))
        } else {
            number = String(format: "%.2g", quantity)
        }
        return "\(number) \(unit)"
    }
}
