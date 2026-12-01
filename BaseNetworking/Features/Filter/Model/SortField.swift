//
//  SortOrder.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 19/11/26.
//

enum SortField: String, CaseIterable, Identifiable {
    case title = "title"
    case priceAsc = "priceAsc"
    case priceDesc = "priceDesc"
    case rating = "rating"
    case stock = "stock"
    case discount = "discount"
    
    var id: Self {self}
    
    var displayName: String {
        switch self {
        case .title:
            "Title"
        case .priceAsc:
            "Lowest Price"
        case .priceDesc:
            "Highest Price"
        case .rating:
            "Rating"
        case .stock:
            "Stock"
        case .discount:
            "Discount"
        }
    }
    
    static let defaultSortField: SortField = .title
}
