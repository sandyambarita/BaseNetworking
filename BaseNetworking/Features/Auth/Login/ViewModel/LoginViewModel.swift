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
    private(set) var isLoading: Bool = false
    private(set) var authenticatedUser: User?
    var isPresentAlert: Bool = false
    var errorMessage: String?

    private let service: any LoginService
    private let tokenStorage: any AuthTokenStorage

    init(
        username: String = "emilys",
        password: String = "emilyspass",
        service: any LoginService = DefaultLoginService(),
        tokenStorage: any AuthTokenStorage = KeychainAuthTokenStorage()
    ) {
        self.username = username
        self.password = password
        self.service = service
        self.tokenStorage = tokenStorage
    }

    private var trimmedUsername: String {
        username.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isFormValid: Bool {
        !trimmedUsername.isEmpty && !password.isEmpty
    }

    func login() async -> Bool {
        guard !isLoading else { return false }

        guard isFormValid else {
            errorMessage = "Username dan password tidak boleh kosong."
            isPresentAlert = true
            return false
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await service.login(username: trimmedUsername, password: password)
            let tokens = AuthTokens(
                accessToken: response.accessToken,
                refreshToken: response.refreshToken
            )
            try tokenStorage.save(tokens: tokens)
            authenticatedUser = response
            return true
        } catch APIError.taskCancellation, is CancellationError {
            return false
        } catch {
            errorMessage = error.localizedDescription
            isPresentAlert = true
            return false
        }
    }
}
