import SwiftUI
import SwiftData

struct PlannerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var plans: [MealPlan]
    @Query(sort: \Recipe.name) private var recipes: [Recipe]

    @State private var weekOffset = 0
    @State private var pickerTarget: PickerTarget?

    private var calendar: Calendar { .current }

    private var referenceDate: Date {
        calendar.date(byAdding: .weekOfYear, value: weekOffset, to: .now) ?? .now
    }

    private var weekDays: [Date] {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: referenceDate) else {
            return []
        }
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: interval.start)
        }
    }

    private var weekTitle: String {
        if weekOffset == 0 { return "This Week" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = weekDays.first ?? referenceDate
        return "Week of \(formatter.string(from: start))"
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(weekDays, id: \.self) { day in
                    DaySection(
                        day: day,
                        plans: plans,
                        recipes: recipes,
                        onAdd: { type in
                            pickerTarget = PickerTarget(day: day, mealType: type)
                        },
                        onDelete: deleteplan
                    )
                }
            }
            .navigationTitle("Planner")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        weekOffset -= 1
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .accessibilityLabel("Previous week")
                }
                ToolbarItem(placement: .principal) {
                    Text(weekTitle)
                        .font(.headline)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        weekOffset += 1
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .accessibilityLabel("Next week")
                }
            }
            .sheet(item: $pickerTarget) { target in
                RecipePickerSheet(
                    day: target.day,
                    mealType: target.mealType,
                    recipes: recipes
                )
            }
        }
    }

    private func deleteplan(_ plan: MealPlan) {
        MealReminders.cancel(plan)
        modelContext.delete(plan)
        try? modelContext.save()
    }
}

// MARK: - PickerTarget

private struct PickerTarget: Identifiable {
    let id = UUID()
    let day: Date
    let mealType: MealType
}

// MARK: - DaySection

private struct DaySection: View {
    let day: Date
    let plans: [MealPlan]
    let recipes: [Recipe]
    let onAdd: (MealType) -> Void
    let onDelete: (MealPlan) -> Void

    private var calendar: Calendar { .current }

    private var isToday: Bool {
        calendar.isDateInToday(day)
    }

    private var headerText: String {
        let formatted = day.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
        return isToday ? "\(formatted) · Today" : formatted
    }

    private func plan(for type: MealType) -> MealPlan? {
        plans.first { plan in
            calendar.isDate(plan.date, inSameDayAs: day) && plan.type == type
        }
    }

    var body: some View {
        Section {
            ForEach(MealType.allCases) { mealType in
                if let plan = plan(for: mealType) {
                    AssignedMealRow(plan: plan, onDelete: onDelete)
                } else {
                    EmptyMealRow(mealType: mealType, onAdd: onAdd)
                }
            }
            if recipes.isEmpty {
                Text("Add recipes to start planning meals.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text(headerText)
                .fontWeight(isToday ? .bold : .regular)
        }
    }
}

// MARK: - AssignedMealRow

private struct AssignedMealRow: View {
    let plan: MealPlan
    let onDelete: (MealPlan) -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(plan.type.label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(plan.recipe?.name ?? "Unknown")
                    .font(.body)
                if let servings = plan.recipe?.servings {
                    Text("Serves \(servings)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                onDelete(plan)
            } label: {
                Label("Remove", systemImage: "trash")
            }
        }
    }
}

// MARK: - EmptyMealRow

private struct EmptyMealRow: View {
    let mealType: MealType
    let onAdd: (MealType) -> Void

    var body: some View {
        HStack {
            Text(mealType.label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                onAdd(mealType)
            } label: {
                Text("Add")
                    .font(.subheadline)
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Add \(mealType.label)")
        }
    }
}

// MARK: - RecipePickerSheet

private struct RecipePickerSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let day: Date
    let mealType: MealType
    let recipes: [Recipe]

    var body: some View {
        NavigationStack {
            List(recipes) { recipe in
                Button {
                    assignRecipe(recipe)
                } label: {
                    VStack(alignment: .leading) {
                        Text(recipe.name)
                            .font(.body)
                            .foregroundStyle(.primary)
                        if !recipe.summary.isEmpty {
                            Text(recipe.summary)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Choose Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func assignRecipe(_ recipe: Recipe) {
        let plan = MealPlan(date: day, mealType: mealType)
        plan.recipe = recipe
        modelContext.insert(plan)
        try? modelContext.save()
        MealReminders.sync(plan)
        dismiss()
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return PlannerView()
        .modelContainer(container)
}
