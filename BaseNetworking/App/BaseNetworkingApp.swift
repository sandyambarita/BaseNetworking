//
//  BaseNetworkingApp.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 17/11/26.
//

import SwiftUI

@main
struct BaseNetworkingApp: App {
    @State private var coordinator = Coordinator()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(coordinator)
        }
    }
}
