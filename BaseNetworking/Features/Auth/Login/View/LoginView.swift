//
//  LoginView.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import SwiftUI

struct LoginView: View {
    @Environment(Coordinator.self) private var coordinator
    @State private var vm: LoginViewModel
    @State private var isPasswordVisible = false

    init(vm: LoginViewModel = LoginViewModel()) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 16) {
            headerView
            inputFieldsView
            loginButton
                .disabled(vm.isLoading || !vm.isFormValid)
        }
        .alert("Error", isPresented: $vm.isPresentAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(vm.errorMessage ?? "")
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var headerView: some View {
        Text("Sign In")
            .font(.largeTitle.bold())
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var inputFieldsView: some View {
        VStack(spacing: 12) {
            TextField("Enter Your Username", text: $vm.username)
                .font(.subheadline)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(Color(.systemGray6))
                .clipShape(.rect(cornerRadius: 10))

            HStack(spacing: 8) {
                Group {
                    if isPasswordVisible {
                        TextField("Enter Your Password", text: $vm.password)
                    } else {
                        SecureField("Enter Your Password", text: $vm.password)
                    }
                }
                .font(.subheadline)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                        .foregroundStyle(.gray)
                }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .clipShape(.rect(cornerRadius: 10))
        }
    }

    @ViewBuilder
    private var loginButton: some View {
        Button {
            Task {
                let success = await vm.login()
                if success {
                    coordinator.replace(with: .tabbar)
                }
            }
        } label: {
            Group {
                if vm.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Login")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(vm.isFormValid ? Color.blue : Color.gray, in: .capsule)
        }
    }
}

#Preview {
    LoginView(
        vm: LoginViewModel(
            username: "emilys",
            password: "emilyspass",
            service: MockLoginService(),
            tokenStorage: InMemoryAuthTokenStorage()
        )
    )
    .environment(Coordinator())
}
