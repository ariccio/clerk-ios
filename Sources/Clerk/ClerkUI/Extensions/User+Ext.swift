//
//  User+Ext.swift
//  Clerk
//
//  Created by Mike Pitre on 5/1/25.
//

#if os(iOS)

import Foundation

extension User {

    var fullName: String? {
        let fullName: String = [firstName, lastName]
            .compactMap(\.self)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return fullName.isEmptyTrimmed ? nil : fullName
    }

    var intials: String? {
        let initials: String = [firstName ?? "", lastName ?? ""]
            .compactMap(\.self)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return initials.isEmptyTrimmed ? nil : initials
    }

    var identifier: String? {
        if let username: String = username, !username.isEmptyTrimmed {
            return username
        }

        if let primaryEmailAddress: EmailAddress = primaryEmailAddress, !primaryEmailAddress.emailAddress.isEmptyTrimmed {
            return primaryEmailAddress.emailAddress
        }

        if let primaryPhoneNumber: PhoneNumber = primaryPhoneNumber, !primaryPhoneNumber.phoneNumber.isEmptyTrimmed {
            return primaryPhoneNumber.phoneNumber.formattedAsPhoneNumberIfPossible
        }

        return nil
    }

    @MainActor
    var usernameForPasswordKeeper: String {
        guard let userSettings: UserSettings = Clerk.shared.environment.userSettings else { return "" }

        if userSettings.attributes.contains(where: { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "username" && value.enabled && value.usedForFirstFactor
        }),
            let username: String = username
        {
            return username
        }

        if userSettings.attributes.contains(where: { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "email_address" && value.enabled && value.usedForFirstFactor
        }),
            let email: String = primaryEmailAddress?.emailAddress
        {
            return email
        }

        if userSettings.attributes.contains(where: { (key: String, value: UserSettings.Attribute) -> Bool in
            key == "phone_number" && value.enabled && value.usedForFirstFactor
        }),
            let phone: String = primaryPhoneNumber?.phoneNumber
        {
            return phone
        }

        return ""
    }

    @MainActor
    var unconnectedProviders: [OAuthProvider] {
        let socialProviders: [OAuthProvider] = Clerk.shared.environment.allSocialProviders
        let verifiedExternalProviders: [OAuthProvider] = verifiedExternalAccounts.compactMap { (account: ExternalAccount) -> OAuthProvider in
            account.oauthProvider
        }
        return socialProviders.filter { (provider: OAuthProvider) -> Bool in
            !verifiedExternalProviders.contains(provider)
        }
    }

    var phoneNumbersAvailableForMfa: [PhoneNumber] {
        phoneNumbers.filter { (phoneNumber: PhoneNumber) -> Bool in
            !phoneNumber.reservedForSecondFactor
        }
    }

    var phoneNumbersReservedForMfa: [PhoneNumber] {
        phoneNumbers.filter { (phoneNumber: PhoneNumber) -> Bool in
            phoneNumber.verification?.status == .verified && phoneNumber.reservedForSecondFactor
        }
    }

}

#endif
