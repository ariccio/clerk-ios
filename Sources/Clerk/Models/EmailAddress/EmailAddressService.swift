//
//  EmailAddressService.swift
//  Clerk
//
//  Created by Mike Pitre on 7/28/25.
//

import FactoryKit
import Foundation
import Get

extension Container {

    var emailAddressService: Factory<EmailAddressService> {
        self { EmailAddressService() }
    }

}

struct EmailAddressService {

    var create: @MainActor (_ email: String) async throws -> EmailAddress = { (email: String) -> EmailAddress in
        let request: Request<ClientResponse<EmailAddress>> = Request<ClientResponse<EmailAddress>>(
            path: "v1/me/email_addresses",
            method: .post,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)],
            body: ["email_address": email]
        )

        let response: ClientResponse<EmailAddress> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

    var prepareVerification: @MainActor (_ emailAddressId: String, _ strategy: EmailAddress.PrepareStrategy) async throws -> EmailAddress = { (emailAddressId: String, strategy: EmailAddress.PrepareStrategy) -> EmailAddress in
        let request: Request<ClientResponse<EmailAddress>> = Request<ClientResponse<EmailAddress>>(
            path: "/v1/me/email_addresses/\(emailAddressId)/prepare_verification",
            method: .post,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)],
            body: strategy.requestBody
        )

        let response: ClientResponse<EmailAddress> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

    var attemptVerification: @MainActor (_ emailAddressId: String, _ strategy: EmailAddress.AttemptStrategy) async throws -> EmailAddress = { (emailAddressId: String, strategy: EmailAddress.AttemptStrategy) -> EmailAddress in
        let request: Request<ClientResponse<EmailAddress>> = Request<ClientResponse<EmailAddress>>(
            path: "/v1/me/email_addresses/\(emailAddressId)/attempt_verification",
            method: .post,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)],
            body: strategy.requestBody
        )

        let response: ClientResponse<EmailAddress> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

    var destroy: @MainActor (_ emailAddressId: String) async throws -> DeletedObject = { (emailAddressId: String) -> DeletedObject in
        let request: Request<ClientResponse<DeletedObject>> = Request<ClientResponse<DeletedObject>>(
            path: "/v1/me/email_addresses/\(emailAddressId)",
            method: .delete,
            query: [("_clerk_session_id", value: Clerk.shared.session?.id)]
        )

        let response: ClientResponse<DeletedObject> = try await Container.shared.apiClient().send(request).value
        return response.response
    }

}
