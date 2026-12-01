//
//  LoginTests.swift
//  BaseNetworkingTests
//
//  Created by Macbook Pro on 27/11/26.
//

import Foundation
import Testing
@testable import BaseNetworking

struct LoginTests {

    @Test func loginEndpointBuildsExpectedPOSTRequest() throws {
        let endpoint = LoginEndpoint(request: LoginRequest(username: "emilys", password: "emilyspass"))
        let request = try endpoint.makeRequest(baseURL: APIClient.defaultBaseURL)

        #expect(request.url?.absoluteString == "https://dummyjson.com/auth/login")
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")

        let bodyData = try #require(request.httpBody)
        let json = try #require(try JSONSerialization.jsonObject(with: bodyData) as? [String: Any])
        #expect(json["username"] as? String == "emilys")
        #expect(json["password"] as? String == "emilyspass")
    }

    @Test func userEndpointSetsProperBearerHeader() throws {
        let endpoint = UserEndpoint(token: "abc123")
        let request = try endpoint.makeRequest(baseURL: APIClient.defaultBaseURL)

        #expect(request.url?.absoluteString == "https://dummyjson.com/auth/me")
        #expect(request.httpMethod == "GET")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer abc123")
    }

    @Test func refreshTokenEndpointEncodesJSONObjectBody() throws {
        let endpoint = RefreshTokenEndpoint(refreshToken: "refresh-xyz")
        let request = try endpoint.makeRequest(baseURL: APIClient.defaultBaseURL)

        #expect(request.url?.absoluteString == "https://dummyjson.com/auth/refresh")
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")

        let bodyData = try #require(request.httpBody)
        let json = try #require(try JSONSerialization.jsonObject(with: bodyData) as? [String: Any])
        #expect(json["refreshToken"] as? String == "refresh-xyz")
    }

    @Test @MainActor func loginSucceedsAndPersistsTokens() async {
        let storage = InMemoryAuthTokenStorage()
        let vm = LoginViewModel(
            username: "  emilys  ",
            password: "emilyspass",
            service: MockLoginService(user: .example),
            tokenStorage: storage
        )

        #expect(vm.isFormValid)

        let success = await vm.login()

        #expect(success)
        #expect(vm.isLoading == false)
        #expect(vm.errorMessage == nil)
        #expect(vm.authenticatedUser == .example)
        #expect(storage.loadTokens() == AuthTokens(
            accessToken: User.example.accessToken,
            refreshToken: User.example.refreshToken
        ))
    }

    @Test @MainActor func loginFailsWithValidationErrorWhenFieldsEmpty() async {
        let storage = InMemoryAuthTokenStorage()
        let vm = LoginViewModel(
            username: "   ",
            password: "",
            service: MockLoginService(user: .example),
            tokenStorage: storage
        )

        #expect(vm.isFormValid == false)

        let success = await vm.login()

        #expect(success == false)
        #expect(vm.errorMessage == "Username dan password tidak boleh kosong.")
        #expect(vm.isPresentAlert == true)
        #expect(storage.loadTokens() == nil)
    }

    @Test @MainActor func loginFailsAndSetsServerErrorMessage() async {
        let storage = InMemoryAuthTokenStorage()
        let vm = LoginViewModel(
            username: "emilys",
            password: "wrongpassword",
            service: MockLoginService(error: APIError.requestFailed(statusCode: 400, message: "Invalid credentials")),
            tokenStorage: storage
        )

        let success = await vm.login()

        #expect(success == false)
        #expect(vm.isLoading == false)
        #expect(vm.errorMessage == "Invalid credentials")
        #expect(vm.isPresentAlert == true)
        #expect(vm.authenticatedUser == nil)
        #expect(storage.loadTokens() == nil)
    }

    @Test @MainActor func loginCancellationDoesNotSetErrorMessage() async {
        let storage = InMemoryAuthTokenStorage()
        let vm = LoginViewModel(
            username: "emilys",
            password: "emilyspass",
            service: MockLoginService(error: APIError.taskCancellation),
            tokenStorage: storage
        )

        let success = await vm.login()

        #expect(success == false)
        #expect(vm.errorMessage == nil)
        #expect(vm.isPresentAlert == false)
        #expect(storage.loadTokens() == nil)
    }

    @Test @MainActor func splashViewModelReflectsStoredAuthTokens() async throws {
        let storage = InMemoryAuthTokenStorage()
        let sessionManager = AuthSessionManager(
            tokenStorage: storage,
            userService: MockUserService(user: .example),
            refreshService: MockAuthRefreshService()
        )
        let splashVM = SplashViewModel(sessionManager: sessionManager)

        #expect(await splashVM.isAuth() == false)

        try storage.save(tokens: AuthTokens(accessToken: "token", refreshToken: "refresh"))
        #expect(await splashVM.isAuth() == true)

        storage.clearTokens()
        #expect(await splashVM.isAuth() == false)
    }

    @Test func authSessionManagerRefreshesTokensOnUnauthorized() async throws {
        let storage = InMemoryAuthTokenStorage(
            initialTokens: AuthTokens(accessToken: "expired", refreshToken: "valid-refresh")
        )
        let refreshed = AuthTokens(accessToken: "new-access", refreshToken: "new-refresh")
        let sessionManager = AuthSessionManager(
            tokenStorage: storage,
            userService: MockUserService(error: APIError.unauthorized),
            refreshService: MockAuthRefreshService(tokens: refreshed)
        )

        let isValid = try await sessionManager.validateSession()

        #expect(isValid == true)
        #expect(storage.loadTokens() == refreshed)
    }

    @Test @MainActor func productsViewModelResetsPaginationAfterSearch() async {
        let sampleProducts = (1...5).map { index in
            Product(
                id: index,
                title: index <= 3 ? "Mascara \(index)" : "Lipstick \(index)",
                description: "Desc",
                category: "beauty",
                price: Double(index),
                discountPercentage: 0,
                rating: 4.5,
                stock: 10,
                brand: "Brand",
                images: [],
                thumbnail: ""
            )
        }
        let vm = ProductsViewModel(
            service: MockProductsService(result: sampleProducts),
            limit: 2
        )

        await vm.fetch(for: "Mascara")
        #expect(vm.products.count == 2)
        #expect(vm.hasMorePage == true)

        await vm.fetchProducts()
        #expect(vm.products.count == 3)
        #expect(vm.hasMorePage == false)
    }
}
