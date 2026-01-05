//
//  Factor+Sorting.swift
//  Clerk
//
//  Created by Mike Pitre on 4/21/25.
//

#if os(iOS)

import Foundation

extension Factor {

    private static let strategySortOrderPasswordPref: [String] = [
        "passkey",
        "password",
        "email_code",
        "phone_code"
    ]

    private static let strategySortOrderOtpPref: [String] = [
        "email_code",
        "phone_code",
        "passkey",
        "password"
    ]

    private static let strategySortOrderAllStrategies: [String] = [
        "email_code",
        "phone_code",
        "passkey",
        "password"
    ]

    private static let strategySortOrderBackupCodePref: [String] = [
        "totp",
        "phone_code",
        "backup_code"
    ]

    public struct PasswordPrefComparator: SortComparator {
        public typealias Compared = Factor
        public var order: SortOrder = .forward

        public func compare(_ lhs: Factor, _ rhs: Factor) -> ComparisonResult {
            guard let order1: Array<String>.Index = strategySortOrderPasswordPref.firstIndex(of: lhs.strategy),
                let order2: Array<String>.Index = strategySortOrderPasswordPref.firstIndex(of: rhs.strategy)
            else {
                return .orderedSame
            }
            return order1 < order2 ? .orderedAscending : .orderedDescending
        }
    }

    public struct OtpPrefComparator: SortComparator {
        public typealias Compared = Factor
        public var order: SortOrder = .forward

        public func compare(_ lhs: Factor, _ rhs: Factor) -> ComparisonResult {
            guard let order1: Array<String>.Index = strategySortOrderOtpPref.firstIndex(of: lhs.strategy),
                let order2: Array<String>.Index = strategySortOrderOtpPref.firstIndex(of: rhs.strategy)
            else {
                return .orderedSame
            }
            return order1 < order2 ? .orderedAscending : .orderedDescending
        }
    }

    public struct BackupCodePrefComparator: SortComparator {
        public typealias Compared = Factor
        public var order: SortOrder = .forward

        public func compare(_ lhs: Factor, _ rhs: Factor) -> ComparisonResult {
            guard let order1: Array<String>.Index = strategySortOrderBackupCodePref.firstIndex(of: lhs.strategy),
                let order2: Array<String>.Index = strategySortOrderBackupCodePref.firstIndex(of: rhs.strategy)
            else {
                return .orderedSame
            }
            return order1 < order2 ? .orderedAscending : .orderedDescending
        }
    }

    public struct AllStrategiesButtonsComparator: SortComparator {
        public typealias Compared = Factor
        public var order: SortOrder = .forward

        public func compare(_ lhs: Factor, _ rhs: Factor) -> ComparisonResult {
            guard let order1: Array<String>.Index = strategySortOrderAllStrategies.firstIndex(of: lhs.strategy),
                let order2: Array<String>.Index = strategySortOrderAllStrategies.firstIndex(of: rhs.strategy)
            else {
                return .orderedSame
            }
            return order1 < order2 ? .orderedAscending : .orderedDescending
        }
    }

    public static let passwordPrefComparator: PasswordPrefComparator = PasswordPrefComparator()
    public static let otpPrefComparator: OtpPrefComparator = OtpPrefComparator()
    public static let backupCodePrefComparator: BackupCodePrefComparator = BackupCodePrefComparator()
    public static let allStrategiesButtonsComparator: AllStrategiesButtonsComparator = AllStrategiesButtonsComparator()
}

#endif
