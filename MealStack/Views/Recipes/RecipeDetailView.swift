import SwiftUI
import SwiftData

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var showingCookingMode = false
    @State private var showingEditForm = false

    var body: some View {
        List {
            if !recipe.summary.isEmpty {
                Section {
                    Text(recipe.summary)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Ingredients") {
                ForEach(recipe.sortedIngredients) { ingredient in
                    HStack {
                        Text(ingredient.name)
                        Spacer()
                        Text(GroceryEngine.displayQuantity(ingredient.quantity, unit: ingredient.unit))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if !recipe.steps.isEmpty {
                Section("Steps") {
                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1).")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(minWidth: 24, alignment: .leading)
                            Text(step)
                                .font(.subheadline)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

        }
        .safeAreaInset(edge: .bottom) {
            Button {
                showingCookingMode = true
            } label: {
                Label("Start Cooking", systemImage: "flame.fill")
                    .frame(maxWidth: .infinity)
                    .font(.headline)
            }
            .accessibilityLabel("Start Cooking")
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.bar)
        }
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") {
                    showingEditForm = true
                }
            }
        }
        .sheet(isPresented: $showingEditForm) {
            RecipeFormView(recipe: recipe)
        }
        .fullScreenCover(isPresented: $showingCookingMode) {
            CookingModeView(recipe: recipe)
        }
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    let recipe = try! container.mainContext.fetch(FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.name)])).first!
    return NavigationStack {
        RecipeDetailView(recipe: recipe)
    }
    .modelContainer(container)
}
