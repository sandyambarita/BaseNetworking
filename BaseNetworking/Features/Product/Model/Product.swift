//
//  Product.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//
import Foundation

struct Products: Codable, Sendable {
    let products: [Product]
    let limit: Int
    let skip: Int
    let total: Int
    
    init(products: [Product], limit: Int, skip: Int, total: Int) {
        self.products = products
        self.limit = limit
        self.skip = skip
        self.total = total
    } 
}

struct Product: Codable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let description: String
    let category: String
    let price: Double
    let discountPercentage: Double
    let rating: Double
    let stock: Int
    let brand: String?
    let images: [String]
    let thumbnail: String
}

extension Product {
    static let example = Product(
        id: 1,
        title: "Essence Mascara Lash Princess",
        description: "The Essence Mascara Lash Princess is a popular mascara known for its volumizing and lengthening effects. Achieve dramatic lashes with this long-lasting and cruelty-free formula.",
        category: "beauty",
        price: 9.99,
        discountPercentage: 10.48,
        rating: 2.56,
        stock: 99,
        brand: "Essence",
        images: [
            "https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/1.webp"
        ],
        thumbnail: "https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/thumbnail.webp"
    )
}
