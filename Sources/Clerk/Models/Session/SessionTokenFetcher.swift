//
//  SessionTokenFetcher.swift
//  Clerk
//
//  Created by Mike Pitre on 1/19/25.
//

import FactoryKit
import Foundation
import Get

// The purpose of this actor is to NOT trigger refreshes of tokens if a refresh is already in progress.
// This is not a token cache. It is only responsible to returning in progress tasks to refresh a token.
actor SessionTokenFetcher {
    static let shared: SessionTokenFetcher = SessionTokenFetcher()

    // Key is `tokenCacheKey` property of a `session`
    var tokenTasks: [String: Task<TokenResource?, Error>] = [:]

    func getToken(_ session: Session, options: Session.GetTokenOptions = .init()) async throws -> TokenResource? {

        let cacheKey: String = session.tokenCacheKey(template: options.template)

        if let inProgressTask: Task<TokenResource?, Error> = tokenTasks[cacheKey] {
            return try await inProgressTask.value
        }

        let task: Task<TokenResource?, Error> = Task { () -> TokenResource? in
            return try await fetchToken(session, options: options)
        }

        tokenTasks[cacheKey] = task

        let result: Result<TokenResource?, Error> = await task.result

        // clear the inProgressTask on success AND failure
        tokenTasks[cacheKey] = nil

        return try result.get()
    }

    /**
       Internal function to get the session token. Checks the cache first.
       */
    @discardableResult @MainActor
    func fetchToken(_ session: Session, options: Session.GetTokenOptions = .init()) async throws -> TokenResource? {
        let cacheKey: String = session.tokenCacheKey(template: options.template)

        if options.skipCache == false,
            let token: TokenResource = await SessionTokensCache.shared.getToken(cacheKey: cacheKey),
            let expiresAt: Date = token.decodedJWT?.expiresAt,
            Date.now.distance(to: expiresAt) > options.expirationBuffer
        {
            return token
        }

        var token: TokenResource?

        if let template: String = options.template {
            let request: Request<TokenResource?> = Request<TokenResource?>.init(
                path: "/v1/client/sessions/\(session.id)/tokens/\(template)",
                method: .post
            )
            token = try await Container.shared.apiClient().send(request).value
        } else {
            let request: Request<TokenResource?> = Request<TokenResource?>.init(
                path: "/v1/client/sessions/\(session.id)/tokens",
                method: .post
            )
            token = try await Container.shared.apiClient().send(request).value
        }

        if let token: TokenResource = token {
            await SessionTokensCache.shared.insertToken(token, cacheKey: cacheKey)
        }

        return token
    }

}

actor SessionTokensCache {
    static let shared: SessionTokensCache = SessionTokensCache()

    private var cache: [String: TokenResource] = [:]

    /// Returns a session token from the cache.
    /// - Parameter cacheKey: cacheKey is the session id + template name if there is one.
    ///                       For example, `sess_abc12345` or `sess_abc12345-supabase`.
    /// - Returns: ``TokenResource``
    func getToken(cacheKey: String) -> TokenResource? {
        cache[cacheKey]
    }

    /// Inserts a session token into the cache.
    /// - Parameters:
    ///   - token: ``TokenResource``
    ///   - cacheKey: cacheKey is the session id + template name if there is one.
    ///               For example, `sess_abc12345` or `sess_abc12345-supabase`.
    func insertToken(_ token: TokenResource, cacheKey: String) {
        cache[cacheKey] = token
    }
}
