//
//  CategoryViewModel.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class CategoryViewModel {
    private let service: any CategoriesService
    private(set) var categories: [String] = []
    private(set) var errorMessage: String?

    init(service: any CategoriesService = DefaultCategoriesService()) {
        self.service = service
    }

    func fetchCategory() async {
        do {
            errorMessage = nil
            categories = try await service.fetch()
        } catch APIError.taskCancellation, is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
