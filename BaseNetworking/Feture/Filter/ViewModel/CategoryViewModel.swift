//
//  CategoryViewModel.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//
import Foundation

@Observable class CategoryViewModel {
    let service: CategoriesService
    var categories: [String] = []
    var errorMessage: String?
    
    init(service: CategoriesService = DefaultCategoriesService()) {
        self.service = service
    }
    
    func fetchCategory() async {
        do {
            categories = try await service.fetch()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
}




import Playgrounds

#Playground {
    let vm = CategoryViewModel()
    await vm.fetchCategory()
}
