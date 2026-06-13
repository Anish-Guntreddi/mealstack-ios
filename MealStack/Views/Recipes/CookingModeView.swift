import SwiftData
import SwiftUI
import UIKit

struct CookingModeView: View {
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                if !recipe.steps.isEmpty {
                    Text("Step \(step + 1) of \(recipe.steps.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No Steps")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title3)
                }
                .accessibilityLabel("Close Cooking Mode")
            }
            .padding()

            if !recipe.steps.isEmpty {
                ProgressView(
                    value: Double(step + 1),
                    total: Double(max(recipe.steps.count, 1))
                )
                .padding(.horizontal)
            }

            if recipe.steps.isEmpty {
                Spacer()
                Text("This recipe has no steps yet.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            } else {
                // Center: step text
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text(recipe.steps[step])
                            .font(.system(size: 28, weight: .semibold))
                            .minimumScaleFactor(0.5)
                            .padding(.top, 32)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                            .id(step)

                        DisclosureGroup("Ingredients") {
                            ForEach(recipe.sortedIngredients) { ingredient in
                                HStack {
                                    Text(ingredient.name)
                                    Spacer()
                                    Text(GroceryEngine.displayQuantity(ingredient.quantity, unit: ingredient.unit))
                                        .foregroundStyle(.secondary)
                                }
                                .font(.subheadline)
                                .padding(.vertical, 2)
                            }
                        }
                        .font(.subheadline)
                    }
                    .padding()
                }

                Spacer(minLength: 0)

                // Bottom navigation
                HStack(spacing: 16) {
                    Button {
                        withAnimation {
                            step -= 1
                        }
                    } label: {
                        Text("Previous Step")
                            .frame(maxWidth: .infinity)
                    }
                    .accessibilityLabel("Previous Step")
                    .buttonStyle(.bordered)
                    .disabled(step == 0)

                    if step < recipe.steps.count - 1 {
                        Button {
                            withAnimation {
                                step += 1
                            }
                        } label: {
                            Text("Next Step")
                                .frame(maxWidth: .infinity)
                        }
                        .accessibilityLabel("Next Step")
                        .buttonStyle(.borderedProminent)
                    } else {
                        Button {
                            dismiss()
                        } label: {
                            Text("Finish")
                                .frame(maxWidth: .infinity)
                        }
                        .accessibilityLabel("Finish")
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding()
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    let recipe = try! container.mainContext.fetch(FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.name)])).first!
    return CookingModeView(recipe: recipe)
        .modelContainer(container)
}
