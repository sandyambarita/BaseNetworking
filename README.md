# BaseNetworking

A modular SwiftUI iOS sample application demonstrating a clean, protocol-oriented networking layer using Swift Concurrency (`async/await`), Keychain-backed authentication & token refresh, `@Observable` state management, Coordinator-based navigation, and unit testing with Swift Testing.

Powered by [DummyJSON](https://dummyjson.com) as the sample REST API.

---

## Features

- **Protocol-Oriented Networking Layer**
  - Generic `HTTPClient` & `APIClient` with `Sendable` conformance and `@concurrent` fetching.
  - Type-safe `Endpoint` protocol for defining paths, HTTP methods, query items, headers, request bodies, and response decoding.
  - Extensible `RequestInterceptor` support for adapting outgoing `URLRequest`s.
  - Typed `APIError` handling (`401`, `404`, `429`, `5xx`, decoding, network, and task cancellation).
- **Authentication & Session Management**
  - Login flow (`/auth/login`) with form validation and error handling.
  - Secure token persistence using iOS **Keychain** (`KeychainAuthTokenStorage`) with an in-memory storage double (`InMemoryAuthTokenStorage`) for previews and unit tests.
  - Automatic session validation on splash (`/auth/me`) and silent token refresh (`/auth/refresh`) via `AuthSessionManager`.
- **Product Browsing & Filtering**
  - Paginated product list (`skip` & `limit`) with infinite scrolling and search support.
  - Category fetching and sorting options (`Filter` feature).
- **Navigation & Architecture**
  - Feature-based modular folder structure (MVVM + Service layer).
  - Centralized `Coordinator` using Swift's `Observation` framework (`@Observable`).
  - Zero third-party dependencies.
- **Testing**
  - Unit tests built with Apple's **Swift Testing** framework (`import Testing`), covering endpoint construction, view model state, validation, and session flows.

---

## Project Structure

```text
BaseNetworking/
├── App/
│   ├── BaseNetworkingApp.swift     # App entry point & Coordinator injection
│   ├── AppRootView.swift           # Root NavigationStack & route destination mapping
│   └── Coordinator.swift           # Route definitions and navigation state
├── Core/
│   ├── SplashView.swift            # Initial session check screen
│   └── SplashViewModel.swift
├── Network/
│   ├── APIClient.swift             # HTTPClient protocol, RequestInterceptor, APIClient
│   ├── Endpoint.swift              # Endpoint protocol & HTTPMethod
│   └── APIError.swift              # Typed API & server error definitions
└── Features/
    ├── Auth/
    │   ├── AuthTokenStorage.swift  # Keychain & In-Memory token storage
    │   ├── Login/                  # Endpoint, Model, Service, View, ViewModel
    │   └── Session/                # AuthSessionManager & RefreshTokenEndpoint
    ├── Filter/                     # Categories & sorting (Endpoint, Model, Service, View, ViewModel)
    ├── Product/                    # Product list, search & pagination
    ├── Profile/                    # Authenticated user endpoint & service
    ├── Favourite/                  # Favourite feature placeholder
    └── Tabbar/
        └── TabbarView.swift        # Main tab container (Home, Favourite, Profile)

BaseNetworkingTests/
├── BaseNetworkingTests.swift
└── LoginTests.swift                # Endpoint & LoginViewModel unit tests
```

---

## Requirements

- **Xcode** (supporting iOS 26.5 SDK / Swift 5+ with Swift Concurrency)
- **iOS 26.5+** deployment target (configurable in project build settings)
- Internet connection to reach `https://dummyjson.com`

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/<your-username>/BaseNetworking.git
   cd BaseNetworking
   ```

2. **Open in Xcode**
   ```bash
   open BaseNetworking.xcodeproj
   ```

3. **Run the app**
   - Select an iOS Simulator in Xcode.
   - Press `Cmd + R` to build and run.

4. **Demo Credentials**
   You can log in using any valid test account from [DummyJSON Users](https://dummyjson.com/users), for example:
   - **Username:** `emilys`
   - **Password:** `emilyspass`

---

## Running Tests

Run unit tests directly in Xcode with `Cmd + U`, or via command line:

```bash
xcodebuild test \
  -project BaseNetworking.xcodeproj \
  -scheme BaseNetworking \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

---

## Usage Example: Adding a New Endpoint

```swift
struct ExampleEndpoint: Endpoint {
    typealias Response = ExampleResponse

    let path = "/example"
    let method: HTTPMethod = .get
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: "10")]
    }
}

let client = APIClient()
let response = try await client.fetch(endpoint: ExampleEndpoint())
```

---

## License

This project is open source and available under the [MIT License](LICENSE).
