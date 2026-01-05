//
//  SignInWithAppleUtils.swift
//  Clerk
//
//  Created by Mike Pitre on 4/11/25.
//

#if os(iOS)

import AuthenticationServices
import Foundation

enum SignInWithAppleUtils {

    @discardableResult @MainActor
    static func signIn() async throws -> TransferFlowResult {
        let credential: ASAuthorizationAppleIDCredential = try await SignInWithAppleHelper.getAppleIdCredential()
        let idToken: String = credential.tokenString

        if Clerk.shared.environment.signUpIsPublic {
            let firstName: String? = credential.fullName?.givenName.nilIfEmpty
            let lastName: String? = credential.fullName?.familyName.nilIfEmpty
            return try await SignUp.authenticateWithIdToken(provider: .apple, idToken: idToken, firstName: firstName, lastName: lastName)
        } else {
            return try await SignIn.authenticateWithIdToken(provider: .apple, idToken: idToken)
        }
    }

}

extension ASAuthorizationAppleIDCredential {

  var tokenString: String {
    let token: String? = identityToken.flatMap({ (data: Data) in String(data: data, encoding: .utf8) })
    return token ?? ""
  }

}

#endif
