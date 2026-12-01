//
//  Coordinator.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import SwiftUI
import Observation

enum Route: Hashable {
    case login
    case tabbar
    case productDetail(Product)
}

@MainActor
@Observable
final class Coordinator {
    var path: [Route] = []

    func push(_ route: Route) {
        path.append(route)
    }

    func replace(with route: Route) {
        path = [route]
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
