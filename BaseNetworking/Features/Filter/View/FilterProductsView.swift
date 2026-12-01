//
//  FilterProductsView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 19/11/26.
//

import SwiftUI

struct FilterProductsView: View {
    @State private var categoriesVM: CategoryViewModel

    @Binding var sortOrder: SortField?
    @Binding var selectionCategories: String?

    @Environment(\.dismiss) private var dismiss

    init(
        categoriesVM: CategoryViewModel = CategoryViewModel(),
        sortOrder: Binding<SortField?>,
        selectionCategories: Binding<String?>
    ) {
        _categoriesVM = State(initialValue: categoriesVM)
        _sortOrder = sortOrder
        _selectionCategories = selectionCategories
    }

    var body: some View {
        NavigationStack {
            List {
                Picker("Sort By", selection: $sortOrder) {
                    ForEach(SortField.allCases) {
                        Text($0.displayName)
                            .tag(Optional($0))
                    }
                }
                .pickerStyle(.inline)

                Picker("Categories", selection: $selectionCategories) {
                    ForEach(categoriesVM.categories, id: \.self) { category in
                        Text(category.capitalized)
                            .tag(Optional(category))
                    }
                }
                .pickerStyle(.inline)
            }
            .navigationTitle("Filter Products")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear") {
                        sortOrder = .defaultSortField
                        selectionCategories = nil
                        dismiss()
                    }
                }
            }
            .task {
                await categoriesVM.fetchCategory()
            }
        }
    }
}

#Preview {
    @Previewable @State var sortOrder: SortField? = .discount
    @Previewable @State var selectionCategories: String? = nil

    FilterProductsView(
        categoriesVM: CategoryViewModel(service: MockCategoriesService()),
        sortOrder: $sortOrder,
        selectionCategories: $selectionCategories
    )
}
