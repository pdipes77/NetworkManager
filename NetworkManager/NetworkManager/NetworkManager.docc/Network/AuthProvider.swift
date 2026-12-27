import Foundation

struct AuthTokens: Sendable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date

    var isExpired: Bool {
        Date() >= expiresAt.addingTimeInterval(-10)
    }
}

struct LoginCredentials: Sendable {
    let username: String
    let password: String

    static let `default` = LoginCredentials(username: "default_user", password: "default_password")
}

enum AuthError: Error, Sendable {
    case invalidCredentials
    case missingRefreshToken
    case refreshFailed
}

/// Self-sufficient authentication contract that exposes current/valid access and refresh tokens
/// to callers such as `NetworkManager`.
protocol AuthSessionProviding: Sendable {
    var accessToken: String? { get }
    var refreshToken: String? { get }
    func authenticateAndGetToken() async throws -> AuthTokens
}

final class AuthProvider: AuthSessionProviding, @unchecked Sendable {
    private let lock = NSLock()
    private let credentials: LoginCredentials
    private var tokens: AuthTokens?
    private var activeAuthTask: Task<AuthTokens, Error>?

    var accessToken: String? {
        lock.withLock {
            tokens?.accessToken
        }
    }

    var refreshToken: String? {
        lock.withLock {
            tokens?.refreshToken
        }
    }

    init(
        credentials: LoginCredentials = .default,
        initialTokens: AuthTokens? = nil
    ) {
        self.credentials = credentials
        self.tokens = initialTokens
    }

    func authenticateAndGetToken() async throws -> AuthTokens {
        let existingTask: Task<AuthTokens, Error>? = lock.withLock { activeAuthTask }
        if let existingTask {
            return try await existingTask.value
        }

        let currentTokens: AuthTokens? = lock.withLock { tokens }
        if let currentTokens, !currentTokens.isExpired {
            return currentTokens
        }

        let task = Task<AuthTokens, Error> { [weak self] in
            defer {
                self?.lock.withLock {
                    self?.activeAuthTask = nil
                }
            }

            guard let self else {
                throw AuthError.refreshFailed
            }

            let resolvedTokens: AuthTokens
            if let existing = self.lock.withLock({ self.tokens }), !existing.refreshToken.isEmpty {
                resolvedTokens = try await self.performRefresh(using: existing.refreshToken)
            } else {
                resolvedTokens = try await self.performLogin(with: self.credentials)
            }

            self.lock.withLock {
                self.tokens = resolvedTokens
            }

            return resolvedTokens
        }

        lock.withLock {
            self.activeAuthTask = task
        }

        return try await task.value
    }

    private func performLogin(with credentials: LoginCredentials) async throws -> AuthTokens {
        guard !credentials.username.isEmpty, !credentials.password.isEmpty else {
            throw AuthError.invalidCredentials
        }

        // Replace with your real login network call
        return AuthTokens(
            accessToken: "access_\(credentials.username)_\(UUID().uuidString.prefix(8))",
            refreshToken: "refresh_\(UUID().uuidString.prefix(8))",
            expiresAt: Date().addingTimeInterval(900)
        )
    }

    private func performRefresh(using refreshToken: String) async throws -> AuthTokens {
        guard !refreshToken.isEmpty else {
            throw AuthError.missingRefreshToken
        }

        // Replace with your real refresh-token network call
        return AuthTokens(
            accessToken: "refreshed_access_\(UUID().uuidString.prefix(8))",
            refreshToken: refreshToken,
            expiresAt: Date().addingTimeInterval(900)
        )
    }
}
