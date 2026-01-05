//
//  String+UIExt.swift.swift
//  Clerk
//
//  Created by Mike Pitre on 4/29/25.
//

#if os(iOS)

import FactoryKit
import Foundation
import PhoneNumberKit

extension String {
    var formattedAsPhoneNumberIfPossible: String {
        let utility: PhoneNumberUtility = Container.shared.phoneNumberUtility()
        let partialFormatter: PartialFormatter = PartialFormatter(utility: utility, withPrefix: true)
        return partialFormatter.formatPartial(self).nonBreaking
    }

    var isPhoneNumber: Bool {
        let utility: PhoneNumberUtility = Container.shared.phoneNumberUtility()
        return utility.isValidPhoneNumber(self)
    }
}

#endif
