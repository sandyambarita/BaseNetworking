//
//  SplashView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import SwiftUI

struct SplashView: View {
    @State private var vm: SplashViewModel
    @Environment(Coordinator.self) private var coordinator

    init(vm: SplashViewModel = SplashViewModel()) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "cart")
                .font(.largeTitle)
            Text("Welcome")
        }
        .task {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }

            let isAuth = await vm.isAuth()
            coordinator.replace(with: isAuth ? .tabbar : .login)
        }
        .alert("Error", isPresented: $vm.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(vm.errorMessage)
        }
    }
}

#Preview {
    SplashView(
        vm: SplashViewModel(
            sessionManager: AuthSessionManager(
                tokenStorage: InMemoryAuthTokenStorage(),
                userService: MockUserService(),
                refreshService: MockAuthRefreshService()
            )
        )
    )
    .environment(Coordinator())
}
