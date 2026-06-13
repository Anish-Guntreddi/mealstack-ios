import SwiftData
import SwiftUI

@main
struct MealStackApp: App {
    private let container = Store.makeContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}
