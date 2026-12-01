protocol ProductsService {
    func fetch(skip: Int, limit: Int) async throws -> [Product]
}

struct DefaultProductsService: ProductsService {
    let client = APIClient()
    
    func fetch(skip: Int, limit: Int) async throws -> [Product] {
        let request = URLRequest(url: URL(string: "https://dummyjson.com/products?limit=10&skip=10")!)
        return try await client.fetch(request: request, type: Products.self).products
    }
}
 
struct MockProductsService: ProductsService {
    let error: APIError? 
    let result: [Product]
    
    init(error: APIError? = nil, result: [Product] = [Product.example]) {
        self.error = error
        self.result = result
    }
    
    func fetch(skip: Int, limit: Int) async throws -> [Product] {
        if let error {
            throw error
        } else {
            result
        }
    }
}
 
