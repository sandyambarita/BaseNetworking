//
//  ProductsListView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import SwiftUI

struct ProductsListView: View {
    let productsVM: ProductsViewModel
    @State private var searchText: String = ""

    var body: some View {
        List {
            ForEach(productsVM.products) { product in
                ProductRow(product: product)
                    .onAppear {
                        guard product.id == productsVM.products.last?.id else { return }
                        Task {
                            await productsVM.fetchProducts()
                        }
                    }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Products")
        .searchable(text: $searchText)
        .overlay(alignment: .bottom) {
            switch productsVM.loadingState {
            case .idle, .initialLoading:
                ProgressView()
                    .controlSize(.large)
                    .frame(maxHeight: .infinity)
            case .loadingMore:
                ProgressView()
                    .controlSize(.extraLarge)
                    .padding()
            case .loaded:
                if productsVM.products.isEmpty {
                    ContentUnavailableView("Not Found", systemImage: "basket")
                }
            case .failed(let error):
                Text(error)
                    .font(.title)
                    .foregroundStyle(.red)
                    .padding()
            }
        }
        .task(id: searchText) {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            await productsVM.fetch(for: searchText)
        }
        .task {
            await productsVM.fetchProducts()
        }
    }
}

#Preview("success") {
    @Previewable @State var vm = ProductsViewModel(
        service: MockProductsService()
    )
    NavigationStack {
        ProductsListView(productsVM: vm)
    }
}

#Preview("error") {
    @Previewable @State var vm = ProductsViewModel(
        service: MockProductsService(error: .invalidResponse)
    )
    NavigationStack {
        ProductsListView(productsVM: vm)
    }
}
