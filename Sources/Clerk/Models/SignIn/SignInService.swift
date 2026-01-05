//
//  SignInService.swift
//  Clerk
//
//  Created by Mike Pitre on 7/28/25.
//

import AuthenticationServices
import FactoryKit
import Foundation
import Get

extension Container {

    var signInService: Factory<SignInService> {
        self { SignInService() }
    }

}

struct SignInService {

    var create: @MainActor (_ strategy: SignIn.CreateStrategy, _ locale: String?) async throws -> SignIn = { (strategy: SignIn.CreateStrategy, locale: String?) -> SignIn in
        var params: SignIn.SignInCreateParams = strategy.params
        params.locale = locale ?? LocaleUtils.userLocale()

        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins",
            method: .post,
            body: params
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var createWithParams: @MainActor (_ params: any Encodable & Sendable) async throws -> SignIn = { (params: any Encodable & Sendable) -> SignIn in
        var body: any Encodable & Sendable = params
        if var json: JSON = try? JSON(encodable: params), case .object(var object) = json {
            if object["locale"] == nil || object["locale"] == .null {
                object["locale"] = .string(LocaleUtils.userLocale())
                json = .object(object)
            }
            body = json
        }

        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins",
            method: .post,
            body: body
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var resetPassword: @MainActor (_ signInId: String, _ params: SignIn.ResetPasswordParams) async throws -> SignIn = { (signInId: String, params: SignIn.ResetPasswordParams) -> SignIn in
        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins/\(signInId)/reset_password",
            method: .post,
            body: params
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var prepareFirstFactor: @MainActor (_ signInId: String, _ strategy: SignIn.PrepareFirstFactorStrategy, _ signIn: SignIn) async throws -> SignIn = { (signInId: String, strategy: SignIn.PrepareFirstFactorStrategy, signIn: SignIn) -> SignIn in
        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins/\(signInId)/prepare_first_factor",
            method: .post,
            body: strategy.params(signIn: signIn)
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var attemptFirstFactor: @MainActor (_ signInId: String, _ strategy: SignIn.AttemptFirstFactorStrategy) async throws -> SignIn = { (signInId: String, strategy: SignIn.AttemptFirstFactorStrategy) -> SignIn in
        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins/\(signInId)/attempt_first_factor",
            method: .post,
            body: strategy.params
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var prepareSecondFactor: @MainActor (_ signInId: String, _ strategy: SignIn.PrepareSecondFactorStrategy, _ signIn: SignIn) async throws -> SignIn = { (signInId: String, strategy: SignIn.PrepareSecondFactorStrategy, signIn: SignIn) -> SignIn in
        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins/\(signInId)/prepare_second_factor",
            method: .post,
            body: strategy.params(signIn: signIn)
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var attemptSecondFactor: @MainActor (_ signInId: String, _ strategy: SignIn.AttemptSecondFactorStrategy) async throws -> SignIn = { (signInId: String, strategy: SignIn.AttemptSecondFactorStrategy) -> SignIn in
        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins/\(signInId)/attempt_second_factor",
            method: .post,
            body: strategy.params
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    var get: @MainActor (_ signInId: String, _ rotatingTokenNonce: String?) async throws -> SignIn = { (signInId: String, rotatingTokenNonce: String?) -> SignIn in
        var queryParams: [(String, String?)] = []
        if let rotatingTokenNonce: String = rotatingTokenNonce {
            queryParams.append((
                "rotating_token_nonce",
                value: rotatingTokenNonce.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
            ))
        }

        let request: Request<ClientResponse<SignIn>> = Request<ClientResponse<SignIn>>.init(
            path: "/v1/client/sign_ins/\(signInId)",
            method: .get,
            query: queryParams
        )

        return try await Container.shared.apiClient().send(request).value.response
    }

    #if !os(tvOS) && !os(watchOS)
    var authenticateWithRedirectStatic: @MainActor (_ strategy: SignIn.AuthenticateWithRedirectStrategy, _ prefersEphemeralWebBrowserSession: Bool) async throws -> TransferFlowResult = { (strategy: SignIn.AuthenticateWithRedirectStrategy, prefersEphemeralWebBrowserSession: Bool) -> TransferFlowResult in
        let signIn: SignIn = try await SignIn.create(strategy: strategy.signInStrategy)

        guard let externalVerificationRedirectUrl: String = signIn.firstFactorVerification?.externalVerificationRedirectUrl, let url: URL = URL(string: externalVerificationRedirectUrl) else {
            throw ClerkClientError(message: "Redirect URL is missing or invalid. Unable to start external authentication flow.")
        }

        let authSession: WebAuthentication = WebAuthentication(url: url, prefersEphemeralWebBrowserSession: prefersEphemeralWebBrowserSession)
        let callbackUrl: URL = try await authSession.start()
        let transferFlowResult: TransferFlowResult = try await signIn.handleOAuthCallbackUrl(callbackUrl)
        return transferFlowResult
    }

    var authenticateWithRedirect: @MainActor (_ signIn: SignIn, _ prefersEphemeralWebBrowserSession: Bool) async throws -> TransferFlowResult = { (signIn: SignIn, prefersEphemeralWebBrowserSession: Bool) -> TransferFlowResult in
        guard let externalVerificationRedirectUrl: String = signIn.firstFactorVerification?.externalVerificationRedirectUrl,
            let url: URL = URL(string: externalVerificationRedirectUrl)
        else {
            throw ClerkClientError(message: "Redirect URL is missing or invalid. Unable to start external authentication flow.")
        }

        let authSession: WebAuthentication = WebAuthentication(url: url, prefersEphemeralWebBrowserSession: prefersEphemeralWebBrowserSession)
        let callbackUrl: URL = try await authSession.start()
        let transferFlowResult: TransferFlowResult = try await signIn.handleOAuthCallbackUrl(callbackUrl)
        return transferFlowResult
    }
    #endif

    #if canImport(AuthenticationServices) && !os(watchOS) && !os(tvOS)
    var getCredentialForPasskey: @MainActor (_ signIn: SignIn, _ autofill: Bool, _ preferImmediatelyAvailableCredentials: Bool) async throws -> String = { (signIn: SignIn, autofill: Bool, preferImmediatelyAvailableCredentials: Bool) -> String in
        guard
            let nonceJSON: JSON = signIn.firstFactorVerification?.nonce?.toJSON(),
            let challengeString: String = nonceJSON["challenge"]?.stringValue,
            let challenge: Data = challengeString.dataFromBase64URL()
        else {
            throw ClerkClientError(message: "Unable to get the challenge for the passkey.")
        }

        let manager: PasskeyHelper = PasskeyHelper()
        var authorization: ASAuthorization

        #if os(iOS) && !targetEnvironment(macCatalyst)
        if autofill {
            authorization = try await manager.beginAutoFillAssistedPasskeySignIn(
                challenge: challenge
            )
        } else {
            authorization = try await manager.signIn(
                challenge: challenge,
                preferImmediatelyAvailableCredentials: preferImmediatelyAvailableCredentials
            )
        }
        #else
        authorization = try await manager.signIn(
            challenge: challenge,
            preferImmediatelyAvailableCredentials: preferImmediatelyAvailableCredentials
        )
        #endif

        guard
            let credentialAssertion: ASAuthorizationPlatformPublicKeyCredentialAssertion = authorization.credential as? ASAuthorizationPlatformPublicKeyCredentialAssertion,
            let authenticatorData: Data = credentialAssertion.rawAuthenticatorData
        else {
            throw ClerkClientError(message: "Invalid credential type.")
        }

        let publicKeyCredential: [String: any Encodable] = [
            "id": credentialAssertion.credentialID.base64EncodedString().base64URLFromBase64String(),
            "rawId": credentialAssertion.credentialID.base64EncodedString().base64URLFromBase64String(),
            "type": "public-key",
            "response": [
                "authenticatorData": authenticatorData.base64EncodedString().base64URLFromBase64String(),
                "clientDataJSON": credentialAssertion.rawClientDataJSON.base64EncodedString().base64URLFromBase64String(),
                "signature": credentialAssertion.signature.base64EncodedString().base64URLFromBase64String(),
                "userHandle": credentialAssertion.userID.base64EncodedString().base64URLFromBase64String()
            ]
        ]

        return try JSON(publicKeyCredential).debugDescription
    }
    #endif

    var authenticateWithIdTokenStatic: @MainActor (_ provider: IDTokenProvider, _ idToken: String) async throws -> TransferFlowResult = { (provider: IDTokenProvider, idToken: String) -> TransferFlowResult in
        let signIn: SignIn = try await SignIn.create(strategy: .idToken(provider: provider, idToken: idToken))
        return try await signIn.handleTransferFlow()
    }

    var authenticateWithIdToken: @MainActor (_ signIn: SignIn) async throws -> TransferFlowResult = { (signIn: SignIn) -> TransferFlowResult in
        try await signIn.handleTransferFlow()
    }

}
