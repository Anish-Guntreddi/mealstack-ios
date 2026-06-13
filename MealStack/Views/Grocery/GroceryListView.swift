import SwiftUI
import SwiftData

struct GroceryListView: View {
    @Query private var allPlans: [MealPlan]
    @Query(sort: \PantryItem.name) private var pantryItems: [PantryItem]

    @State private var usePantry = true
    @State private var checked: Set<String> = []

    private var calendar: Calendar { .current }

    private var startOfToday: Date {
        calendar.startOfDay(for: .now)
    }

    private var endDate: Date {
        calendar.date(byAdding: .day, value: 7, to: startOfToday) ?? startOfToday
    }

    private var plannedMeals: [MealPlan] {
        allPlans.filter { plan in
            plan.date >= startOfToday && plan.date < endDate
        }
    }

    private var plannedMealCount: Int {
        plannedMeals.count
    }

    private var groceryItems: [GroceryItem] {
        let ingredients = plannedMeals.flatMap { plan -> [(name: String, quantity: Double, unit: String)] in
            guard let recipe = plan.recipe else { return [] }
            return recipe.ingredients.map { (name: $0.name, quantity: $0.quantity, unit: $0.unit) }
        }
        let aggregated = GroceryEngine.aggregate(ingredients)
        if usePantry {
            let pantryTuples = pantryItems.map { (name: $0.name, quantity: $0.quantity, unit: $0.unit) }
            return GroceryEngine.subtractingPantry(aggregated, pantry: pantryTuples)
        }
        return aggregated
    }

    private var shareText: String {
        groceryItems
            .filter { !checked.contains($0.key) }
            .map { "- \(GroceryEngine.displayQuantity($0.quantity, unit: $0.unit)) \($0.name)" }
            .joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            Group {
                if groceryItems.isEmpty {
                    ContentUnavailableView(
                        "Nothing to Buy",
                        systemImage: "cart",
                        description: Text("Plan some meals or check your pantry coverage.")
                    )
                } else {
                    List {
                        Section {
                            Toggle(isOn: $usePantry) {
                                Label("Subtract pantry stock", systemImage: "cabinet")
                            }
                        }

                        Section {
                            ForEach(groceryItems) { item in
                                GroceryItemRow(
                                    item: item,
                                    isChecked: checked.contains(item.key),
                                    onToggle: { toggleChecked(item) }
                                )
                            }
                        } header: {
                            Text("\(groceryItems.count) items · \(plannedMealCount) planned meals this week")
                        }
                    }
                }
            }
            .navigationTitle("Groceries")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(
                        item: shareText,
                        subject: Text("Grocery List"),
                        message: Text("My grocery list for the week")
                    )
                    .disabled(groceryItems.filter { !checked.contains($0.key) }.isEmpty)
                }
            }
        }
    }

    private func toggleChecked(_ item: GroceryItem) {
        if checked.contains(item.key) {
            checked.remove(item.key)
        } else {
            checked.insert(item.key)
        }
    }
}

// MARK: - GroceryItemRow

private struct GroceryItemRow: View {
    let item: GroceryItem
    let isChecked: Bool
    let onToggle: () -> Void

    private var displayQty: String {
        GroceryEngine.displayQuantity(item.quantity, unit: item.unit)
    }

    var body: some View {
        Button(action: onToggle) {
            HStack {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isChecked ? .green : .secondary)
                    .font(.title3)
                Text(item.name)
                    .strikethrough(isChecked)
                    .foregroundStyle(isChecked ? .secondary : .primary)
                Spacer()
                Text(displayQty)
                    .foregroundStyle(.secondary)
                    .font(.subheadline)
            }
        }
        .accessibilityLabel("\(item.name), \(displayQty)")
        .accessibilityAddTraits(isChecked ? .isSelected : [])
        .buttonStyle(.plain)
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return GroceryListView()
        .modelContainer(container)
}
