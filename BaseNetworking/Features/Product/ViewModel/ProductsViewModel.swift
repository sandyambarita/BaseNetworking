//
//  ProductsViewModel.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProductsViewModel {
    enum LoadingState: Equatable {
        case idle
        case initialLoading
        case loaded
        case loadingMore
        case failed(String)
    }

    private(set) var products: [Product] = []
    private(set) var loadingState: LoadingState = .idle
    private(set) var hasMorePage: Bool = true

    private var previousSearch: String?
    private var skip: Int = 0
    private let limit: Int
    private let service: any ProductsService

    init(service: any ProductsService = DefaultProductsService(), limit: Int = 10) {
        self.service = service
        self.limit = limit
    }

    func fetchProducts() async {
        guard loadingState != .initialLoading, loadingState != .loadingMore, hasMorePage else {
            return
        }

        let isInitial = products.isEmpty
        loadingState = isInitial ? .initialLoading : .loadingMore

        do {
            let response = try await service.fetch(
                skip: skip,
                limit: limit,
                searchQuery: previousSearch
            )
            products.append(contentsOf: response.products)
            skip += response.products.count
            hasMorePage = products.count < response.total
            loadingState = .loaded
        } catch APIError.taskCancellation, is CancellationError {
            loadingState = products.isEmpty ? .idle : .loaded
        } catch {
            loadingState = .failed(error.localizedDescription)
        }
    }

    func fetch(for searchQuery: String) async {
        guard (previousSearch ?? "") != searchQuery else { return }

        loadingState = .initialLoading
        products = []
        skip = 0
        hasMorePage = true

        do {
            let response = try await service.fetch(skip: 0, limit: limit, searchQuery: searchQuery)
            products = response.products
            skip = response.products.count
            hasMorePage = products.count < response.total
            previousSearch = searchQuery
            loadingState = .loaded
        } catch APIError.taskCancellation, is CancellationError {
            // Ignore cancelled search tasks
        } catch {
            loadingState = .failed(error.localizedDescription)
        }
    }
}
