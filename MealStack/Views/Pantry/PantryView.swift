import SwiftUI
import SwiftData

struct PantryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PantryItem.name) private var items: [PantryItem]

    @State private var showingAddForm = false
    @State private var editingItem: PantryItem?

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Pantry is Empty",
                        systemImage: "cabinet",
                        description: Text("Tap + to add items you already have at home.")
                    )
                } else {
                    List {
                        ForEach(items) { item in
                            HStack {
                                Text(item.name)
                                Spacer()
                                Text(GroceryEngine.displayQuantity(item.quantity, unit: item.unit))
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingItem = item
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    modelContext.delete(item)
                                    try? modelContext.save()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Pantry")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddForm) {
                PantryFormView()
            }
            .sheet(item: $editingItem) { item in
                PantryFormView(item: item)
            }
        }
    }
}

// MARK: - PantryFormView

private struct PantryFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let existingItem: PantryItem?

    @State private var name: String
    @State private var quantityText: String
    @State private var unit: String

    init(item: PantryItem? = nil) {
        self.existingItem = item
        _name = State(initialValue: item?.name ?? "")
        _quantityText = State(initialValue: {
            guard let item else { return "" }
            return item.quantity.truncatingRemainder(dividingBy: 1) == 0
                ? String(Int(item.quantity))
                : String(item.quantity)
        }())
        _unit = State(initialValue: item?.unit ?? IngredientUnit.gram.rawValue)
    }

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Double(quantityText) ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Item name", text: $name)
                    HStack {
                        TextField("Quantity", text: $quantityText)
                            .keyboardType(.decimalPad)
                        Picker("Unit", selection: $unit) {
                            ForEach(IngredientUnit.allCases) { u in
                                Text(u.rawValue).tag(u.rawValue)
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                    }
                }
            }
            .navigationTitle(existingItem == nil ? "Add to Pantry" : "Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!isFormValid)
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let qty = Double(quantityText) ?? 0

        if let item = existingItem {
            item.name = trimmedName
            item.quantity = qty
            item.unit = unit
        } else {
            let item = PantryItem(name: trimmedName, quantity: qty, unit: unit)
            modelContext.insert(item)
        }
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return PantryView()
        .modelContainer(container)
}
