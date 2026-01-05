//
//  Environment+Ext.swift
//  Clerk
//
//  Created by Mike Pitre on 4/14/25.
//

#if os(iOS)

import Foundation

extension Clerk.Environment {

    var authenticatableSocialProviders: [OAuthProvider] {
        guard let social: [String: UserSettings.Social] = userSettings?.social else {
            return []
        }

        let authenticatables: [String: UserSettings.Social] = social.filter { (key: String, value: UserSettings.Social) -> Bool in
            value.authenticatable && value.enabled
        }

        return authenticatables.map({ (entry: (key: String, value: UserSettings.Social)) -> OAuthProvider in
            OAuthProvider(strategy: entry.value.strategy)
        }).sorted()
    }

    var allSocialProviders: [OAuthProvider] {
        guard let social: [String: UserSettings.Social] = userSettings?.social else {
            return []
        }

        let enabledProviders: [String: UserSettings.Social] = social.filter(\.value.enabled)

        return enabledProviders.map({ (entry: (key: String, value: UserSettings.Social)) -> OAuthProvider in
            OAuthProvider(strategy: entry.value.strategy)
        }).sorted()
    }

    var enabledFirstFactorAttributes: [String] {
        guard let userSettings: UserSettings = userSettings else { return [] }

        return userSettings.attributes
            .filter { (key: String, value: UserSettings.Attribute) -> Bool in
                value.enabled && value.usedForFirstFactor
            }
            .map(\.key)
    }

    var mutliSessionModeIsEnabled: Bool {
        guard let authConfig: AuthConfig = authConfig else { return false }
        return authConfig.singleSessionMode == false
    }

    var passwordIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "password" && value.enabled
        }
    }

    var passkeyIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "passkey" && value.enabled
        }
    }

    var mfaIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            value.enabled && value.usedForSecondFactor
        }
    }

    var mfaAuthenticatorAppIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "authenticator_app" && value.enabled && value.usedForSecondFactor
        }
    }

    var mfaPhoneCodeIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "phone_number" && value.enabled && value.usedForSecondFactor
        }
    }

    var mfaBackupCodeIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "backup_code" && value.enabled && value.usedForSecondFactor
        }
    }

    var deleteSelfIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.actions.deleteSelf
    }

    var emailIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "email_address" && value.enabled
        }
    }

    var phoneNumberIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "phone_number" && value.enabled
        }
    }

    var usernameIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "username" && value.enabled
        }
    }

    var firstNameIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "first_name" && value.enabled
        }
    }

    var lastNameIsEnabled: Bool {
        guard let userSettings: UserSettings = userSettings else { return false }
        return userSettings.attributes.contains { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "last_name" && value.enabled
        }
    }

    var signUpIsPublic: Bool {
        guard let userSettings: UserSettings = userSettings else { return true }
        return userSettings.signUp.mode == "public"
    }

}

#endif
