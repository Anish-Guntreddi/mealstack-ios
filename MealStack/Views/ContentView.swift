import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Recipes", systemImage: "book.pages.fill") {
                RecipeListView()
            }
            Tab("Planner", systemImage: "calendar") {
                PlannerView()
            }
            Tab("Groceries", systemImage: "cart.fill") {
                GroceryListView()
            }
            Tab("Pantry", systemImage: "cabinet.fill") {
                PantryView()
            }
        }
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return ContentView()
        .modelContainer(container)
}
