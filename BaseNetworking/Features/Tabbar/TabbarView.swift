//
//  TabbarView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import SwiftUI

struct TabbarView: View {
    @State private var productsVM: ProductsViewModel
    @State private var selectedTab = 0

    @Environment(Coordinator.self) private var coordinator
    private let sessionManager: any AuthSessionManaging

    init(
        productsVM: ProductsViewModel = ProductsViewModel(),
        sessionManager: any AuthSessionManaging = AuthSessionManager()
    ) {
        _productsVM = State(initialValue: productsVM)
        self.sessionManager = sessionManager
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house", value: 0) {
                ProductsListView(productsVM: productsVM)
            }

            Tab("Favourite", systemImage: "heart", value: 1) {
                Text("Favourite list")
            }

            Tab("Profile", systemImage: "person.crop.circle", value: 2) {
                VStack(spacing: 16) {
                    Text("Profile")
                    Button("Logout", role: .destructive) {
                        sessionManager.logout()
                        coordinator.replace(with: .login)
                    }
                }
            }
        }
    }
}

#Preview {
    TabbarView(
        productsVM: ProductsViewModel(service: MockProductsService()),
        sessionManager: AuthSessionManager(
            tokenStorage: InMemoryAuthTokenStorage(),
            userService: MockUserService(),
            refreshService: MockAuthRefreshService()
        )
    )
    .environment(Coordinator())
}
