//
//  UserEndpoint.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 28/11/26.
//

import SwiftUI

struct UserEndpoint: Endpoint {
    typealias Response = User
    
    let path: String = "/auth/me"
    let method: HTTPMethod = .get
    let headers: [String : String] = ["Authorization": "Bearer\(token)"]
    
}
