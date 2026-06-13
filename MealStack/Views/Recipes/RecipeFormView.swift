import SwiftUI
import SwiftData

private struct IngredientRow: Identifiable {
    var id = UUID()
    var name: String = ""
    var quantityText: String = ""
    var unit: String = IngredientUnit.gram.rawValue
}

struct RecipeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let existingRecipe: Recipe?

    @State private var name: String
    @State private var summary: String
    @State private var servings: Int
    @State private var ingredientRows: [IngredientRow]
    @State private var stepRows: [String]

    init(recipe: Recipe? = nil) {
        self.existingRecipe = recipe
        _name = State(initialValue: recipe?.name ?? "")
        _summary = State(initialValue: recipe?.summary ?? "")
        _servings = State(initialValue: recipe?.servings ?? 2)
        if let recipe {
            let rows = recipe.sortedIngredients.map { ingredient in
                IngredientRow(
                    name: ingredient.name,
                    quantityText: ingredient.quantity.truncatingRemainder(dividingBy: 1) == 0
                        ? String(Int(ingredient.quantity))
                        : String(ingredient.quantity),
                    unit: ingredient.unit
                )
            }
            _ingredientRows = State(initialValue: rows.isEmpty ? [IngredientRow()] : rows)
            _stepRows = State(initialValue: recipe.steps.isEmpty ? [""] : recipe.steps)
        } else {
            _ingredientRows = State(initialValue: [IngredientRow()])
            _stepRows = State(initialValue: [""])
        }
    }

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        ingredientRows.contains { row in
            !row.name.trimmingCharacters(in: .whitespaces).isEmpty &&
            (Double(row.quantityText) ?? 0) > 0
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Recipe Info") {
                    TextField("Name", text: $name)
                    TextField("Summary (optional)", text: $summary, axis: .vertical)
                        .lineLimit(2...4)
                    Stepper("Serves \(servings)", value: $servings, in: 1...12)
                }

                Section("Ingredients") {
                    ForEach($ingredientRows) { $row in
                        HStack(alignment: .center, spacing: 8) {
                            TextField("Name", text: $row.name)
                                .frame(maxWidth: .infinity)
                            TextField("Qty", text: $row.quantityText)
                                .keyboardType(.decimalPad)
                                .frame(width: 70)
                                .multilineTextAlignment(.trailing)
                            Picker("Unit", selection: $row.unit) {
                                ForEach(IngredientUnit.allCases) { unit in
                                    Text(unit.rawValue).tag(unit.rawValue)
                                }
                            }
                            .pickerStyle(.menu)
                            .labelsHidden()
                        }
                    }
                    .onDelete { offsets in
                        ingredientRows.remove(atOffsets: offsets)
                        if ingredientRows.isEmpty {
                            ingredientRows.append(IngredientRow())
                        }
                    }
                    Button("Add Ingredient") {
                        ingredientRows.append(IngredientRow())
                    }
                }

                Section("Steps") {
                    ForEach($stepRows.indices, id: \.self) { index in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(index + 1).")
                                .foregroundStyle(.secondary)
                                .padding(.top, 8)
                            TextField("Step \(index + 1)", text: $stepRows[index], axis: .vertical)
                                .lineLimit(2...6)
                        }
                    }
                    .onDelete { offsets in
                        stepRows.remove(atOffsets: offsets)
                        if stepRows.isEmpty {
                            stepRows.append("")
                        }
                    }
                    Button("Add Step") {
                        stepRows.append("")
                    }
                }
            }
            .navigationTitle(existingRecipe == nil ? "New Recipe" : "Edit Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedSummary = summary.trimmingCharacters(in: .whitespaces)
        let validSteps = stepRows
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        if let recipe = existingRecipe {
            // Delete old ingredients and recreate
            for ingredient in recipe.ingredients {
                modelContext.delete(ingredient)
            }
            recipe.name = trimmedName
            recipe.summary = trimmedSummary
            recipe.servings = servings
            recipe.steps = validSteps

            var sortOrder = 0
            for row in ingredientRows {
                let rowName = row.name.trimmingCharacters(in: .whitespaces)
                guard !rowName.isEmpty, let qty = Double(row.quantityText), qty > 0 else { continue }
                let ingredient = Ingredient(name: rowName, quantity: qty, unit: row.unit, sortOrder: sortOrder)
                ingredient.recipe = recipe
                modelContext.insert(ingredient)
                sortOrder += 1
            }
        } else {
            let recipe = Recipe(name: trimmedName, summary: trimmedSummary, servings: servings, steps: validSteps)
            modelContext.insert(recipe)

            var sortOrder = 0
            for row in ingredientRows {
                let rowName = row.name.trimmingCharacters(in: .whitespaces)
                guard !rowName.isEmpty, let qty = Double(row.quantityText), qty > 0 else { continue }
                let ingredient = Ingredient(name: rowName, quantity: qty, unit: row.unit, sortOrder: sortOrder)
                ingredient.recipe = recipe
                modelContext.insert(ingredient)
                sortOrder += 1
            }
        }

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return RecipeFormView()
        .modelContainer(container)
}
