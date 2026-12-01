//
//  FilterProductsView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 19/11/26.
//

import SwiftUI

struct FilterProductsView: View {
    var categoriesVM = CategoryViewModel()
    
    var body: some View {
        List {
            Section("Categories ") {
                ForEach(categoriesVM.categories, id: \.self) { category in
                    Text(category.capitalized)
                }
            }
        }
        .task {
            await categoriesVM.fetchCategory()
        }
    }
}

#Preview {
    FilterProductsView()
}
