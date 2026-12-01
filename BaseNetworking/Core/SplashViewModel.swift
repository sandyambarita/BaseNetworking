//
//  SplashViewModel.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 27/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class SplashViewModel {
    private let sessionManager: any AuthSessionManaging
    private(set) var errorMessage: String = ""
    var showError: Bool = false

    init(sessionManager: any AuthSessionManaging = AuthSessionManager()) {
        self.sessionManager = sessionManager
    }

    func isAuth() async -> Bool {
        do {
            return try await sessionManager.validateSession()
        } catch APIError.taskCancellation, is CancellationError {
            return false
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            return false
        }
    }
}
