//
//  PasskeyService.swift
//  Clerk
//
//  Created by Mike Pitre on 7/28/25.
//

import FactoryKit
import Foundation
import Get

extension Container {

    var passkeyService: Factory<PasskeyService> {
        self { PasskeyService() }
    }

}

struct PasskeyService {

    var create: @MainActor () async throws -> Passkey = { () -> Passkey in
        let request: Request<ClientResponse<Passkey>> = Request<ClientResponse<Passkey>>.init(
            path: "/v1/me/passkeys",
            method: .post,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)]
        )

        let response: ClientResponse<Passkey> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

    var update: @MainActor (_ passkeyId: String, _ name: String) async throws -> Passkey = { (passkeyId: String, name: String) -> Passkey in
        let request: Request<ClientResponse<Passkey>> = Request<ClientResponse<Passkey>>.init(
            path: "/v1/me/passkeys/\(passkeyId)",
            method: .patch,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)],
            body: ["name": name]
        )

        let response: ClientResponse<Passkey> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

    var attemptVerification: @MainActor (_ passkeyId: String, _ credential: String) async throws -> Passkey = { (passkeyId: String, credential: String) -> Passkey in
        let request: Request<ClientResponse<Passkey>> = Request<ClientResponse<Passkey>>.init(
            path: "/v1/me/passkeys/\(passkeyId)/attempt_verification",
            method: .post,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)],
            body: [
                "strategy": "passkey",
                "public_key_credential": credential
            ]
        )

        let response: ClientResponse<Passkey> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

    var delete: @MainActor (_ passkeyId: String) async throws -> DeletedObject = { (passkeyId: String) -> DeletedObject in
        let request: Request<ClientResponse<DeletedObject>> = Request<ClientResponse<DeletedObject>>.init(
            path: "/v1/me/passkeys/\(passkeyId)",
            method: .delete,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)]
        )

        let response: ClientResponse<DeletedObject> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

}
