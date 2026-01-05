//
//  ClerkService.swift
//  Clerk
//
//  Created by Mike Pitre on 7/28/25.
//

import FactoryKit
import Foundation
import Get

extension Container {

    var clerkService: Factory<ClerkService> {
        self { ClerkService() }
    }

}

struct ClerkService {

    var signOut: @MainActor (_ sessionId: String?) async throws -> Void = { (sessionId: String?) async throws -> Void in
        if let sessionId: String = sessionId {
            let request: Request = Request(
                path: "/v1/client/sessions/\(sessionId)/remove",
                method: .post
            )

            try await Container.shared.apiClient().send(request)
        } else {
            let request: Request = Request(
                path: "/v1/client/sessions",
                method: .delete
            )

            try await Container.shared.apiClient().send(request)
        }
    }

    var setActive: @MainActor (_ sessionId: String, _ organizationId: String?) async throws -> Void = { (sessionId: String, organizationId: String?) async throws -> Void in
        let request: Request = Request(
            path: "/v1/client/sessions/\(sessionId)/touch",
            method: .post,
            body: ["active_organization_id": organizationId ?? ""] as [String: String]
        )

        try await Container.shared.apiClient().send(request)
    }

    // MARK: - Keychain Utilities

    var saveClientToKeychain: (_ client: Client) throws -> Void = { (client: Client) throws -> Void in
        let clientData: Data = try JSONEncoder.clerkEncoder.encode(client)
        try Container.shared.keychain().set(clientData, forKey: "cachedClient")
    }

    var loadClientFromKeychain: () throws -> Client? = { () throws -> Client? in
        guard let clientData: Data = try? Container.shared.keychain().data(forKey: "cachedClient") else {
            return nil
        }
        let decoder: JSONDecoder = JSONDecoder.clerkDecoder
        return try decoder.decode(Client.self, from: clientData)
    }

    var saveEnvironmentToKeychain: (_ environment: Clerk.Environment) throws -> Void = { (environment: Clerk.Environment) throws -> Void in
        let encoder: JSONEncoder = JSONEncoder.clerkEncoder
        let environmentData: Data = try encoder.encode(environment)
        try Container.shared.keychain().set(environmentData, forKey: "cachedEnvironment")
    }

    var loadEnvironmentFromKeychain: () throws -> Clerk.Environment? = { () throws -> Clerk.Environment? in
        guard let environmentData: Data = try? Container.shared.keychain().data(forKey: "cachedEnvironment") else {
            return nil
        }
        let decoder: JSONDecoder = JSONDecoder.clerkDecoder
        return try decoder.decode(Clerk.Environment.self, from: environmentData)
    }

}
