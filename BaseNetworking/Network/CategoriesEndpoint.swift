struct CategoriesEndpoint: Endpoint {
    typealias Response = [String]
    
    let path: String = "/products/category-list"
    let method: HTTPMethod = .get
    var queryItems: [URLQueryItem] {
        []
    }
}