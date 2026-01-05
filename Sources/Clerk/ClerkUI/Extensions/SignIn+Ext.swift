//
//  SignIn+Ext.swift
//  Clerk
//
//  Created by Mike Pitre on 4/21/25.
//

#if os(iOS)

import Foundation

extension SignIn {

    @MainActor
    var startingFirstFactor: Factor? {
        let preferredSignInStrategy: SignInStrategy? = Clerk.shared.environment.displayConfig?.preferredSignInStrategy

        if preferredSignInStrategy == .password {
            return factorWhenPasswordIsPreferred
        } else {
            return factorWhenOtpIsPreferred
        }
    }

    var factorWhenPasswordIsPreferred: Factor? {

        // email links are not supported on iOS
        let availableFirstFactors: [Factor]? = supportedFirstFactors?.filter { (factor: Factor) -> Bool in
            factor.strategy != "email_link"
        }

        if let passkeyFactor: Factor = availableFirstFactors?.first(where: { (factor: Factor) -> Bool in
            factor.strategy == "passkey"
        }) {
            return passkeyFactor
        }

        if let passwordFactor: Factor = availableFirstFactors?.first(where: { (factor: Factor) -> Bool in
            factor.strategy == "password"
        }) {
            return passwordFactor
        }

        let sortedFactors: [Factor]? = availableFirstFactors?.sorted(using: Factor.passwordPrefComparator)

        return availableFirstFactors?.first { (factor: Factor) -> Bool in
            factor.safeIdentifier == identifier
        } ?? sortedFactors?.first
    }

    var factorWhenOtpIsPreferred: Factor? {

        // email links are not supported on iOS
        let availableFirstFactors: [Factor]? = supportedFirstFactors?.filter { (factor: Factor) -> Bool in
            factor.strategy != "email_link"
        }

        if let passkeyFactor: Factor = availableFirstFactors?.first(where: { (factor: Factor) -> Bool in
            factor.strategy == "passkey"
        }) {
            return passkeyFactor
        }

        let sortedFactors: [Factor]? = availableFirstFactors?.sorted(using: Factor.otpPrefComparator)

        return sortedFactors?.first { (factor: Factor) -> Bool in
            factor.safeIdentifier == identifier
        } ?? sortedFactors?.first

    }

    func alternativeFirstFactors(currentFactor: Factor?) -> [Factor] {
        // Remove the current factor, reset factors, oauth factors, enterprise SSO factors, saml factors, passkey factors
        let firstFactors: [Factor]? = supportedFirstFactors?.filter { (factor: Factor) -> Bool in
            factor != currentFactor && factor.isResetFactor == false && !(factor.strategy).hasPrefix("oauth_") && factor.strategy != "enterprise_sso" && factor.strategy != "saml"
        }

        return (firstFactors ?? []).sorted(using: Factor.allStrategiesButtonsComparator)
    }

    var startingSecondFactor: Factor? {
        if let totp: Factor = supportedSecondFactors?.first(where: { (factor: Factor) -> Bool in
            factor.strategy == "totp"
        }) {
            return totp
        }

        if let phoneCode: Factor = supportedSecondFactors?.first(where: { (factor: Factor) -> Bool in
            factor.strategy == "phone_code"
        }) {
            return phoneCode
        }

        if let emailCode: Factor = supportedSecondFactors?.first(where: { (factor: Factor) -> Bool in
            factor.strategy == "email_code"
        }) {
            return emailCode
        }

        return supportedSecondFactors?.first
    }

    func alternativeSecondFactors(currentFactor: Factor?) -> [Factor] {
        (supportedSecondFactors?.filter { (factor: Factor) -> Bool in
            factor != currentFactor
        } ?? [])
            .sorted(using: Factor.backupCodePrefComparator)
    }

    var resetPasswordFactor: Factor? {
        if let resetPasswordEmailFactor: Factor = identifyingFirstFactor(strategy: .resetPasswordEmailCode()) {
            return resetPasswordEmailFactor
        } else if let resetPasswordPhoneFactor: Factor = identifyingFirstFactor(strategy: .resetPasswordPhoneCode()) {
            return resetPasswordPhoneFactor
        } else {
            return supportedFirstFactors?.first(where: \.isResetFactor)
        }
    }

}

#endif
