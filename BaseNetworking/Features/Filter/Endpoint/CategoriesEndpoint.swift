//
//  CategoriesEndpoint.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import Foundation

struct CategoriesEndpoint: Endpoint {
    typealias Response = [String]
    
    let path: String = "/products/category-list"
    let method: HTTPMethod = .get
    var queryItems: [URLQueryItem] {
        []
    }
}
