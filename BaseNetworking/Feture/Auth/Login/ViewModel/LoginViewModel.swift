//
//  LoginViewModel.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    var username: String
    var password: String
    var errorMessage: String?
    private(set) var isLoading: Bool = false

    init(username: String = "", password: String = "") {
        self.username = username
        self.password = password
    }

    var isFormValid: Bool {
        !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !password.isEmpty
    }

    func login() async -> Bool {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty, !password.isEmpty else {
            errorMessage = "Username dan password tidak boleh kosong."
            return false
        }

        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        // TODO: Hubungkan ke AuthService / DummyJSON /auth/login
        return true
    }
}
