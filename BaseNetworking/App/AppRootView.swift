//
//  AppRootView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 01/12/26.
//

import SwiftUI

struct AppRootView: View {
    @Environment(Coordinator.self) private var coordinator

    var body: some View {
        @Bindable var coordinator = coordinator

        NavigationStack(path: $coordinator.path) {
            SplashView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .login:
                        LoginView()
                            .navigationBarBackButtonHidden(true)
                    case .tabbar:
                        TabbarView()
                            .navigationBarBackButtonHidden(true)
                    case .productDetail(let product):
                        Text(product.title)
                    }
                }
        }
    }
}

#Preview {
    AppRootView()
        .environment(Coordinator())
}
