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

    init(vm: LoginViewModel = LoginViewModel()) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Sign In")
                .font(.largeTitle.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 12) {
                TextField("Enter Your Username", text: $vm.username)
                    .font(.subheadline)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.username)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .clipShape(.rect(cornerRadius: 10))

                SecureField("Enter Your Password", text: $vm.password)
                    .font(.subheadline)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.password)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .clipShape(.rect(cornerRadius: 10))
            }

            if let errorMessage = vm.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                
            } label: {
                Group {
                    if vm.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Login")
                            .font(.subheadline.weight(.semibold))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(vm.isFormValid ? Color.blue : Color.blue.opacity(0.5), in: .capsule)
            }
            .disabled(vm.isLoading)
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    LoginView(vm: LoginViewModel(username: "username", password: "password"))
        .environment(Coordinator())
}
