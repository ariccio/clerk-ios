//
//  File.swift
//  Clerk
//
//  Created by Mike Pitre on 4/29/25.
//

#if os(iOS)

import FactoryKit
import Foundation
import PhoneNumberKit

extension PhoneNumberKit.PhoneNumberUtility {

    var allCountries: [CountryCodePickerViewController.Country] {
        self
            .allCountries()
            .compactMap({ (country: String) -> CountryCodePickerViewController.Country? in
                CountryCodePickerViewController.Country(for: country, with: self)
            })
            .sorted(by: { (lhs: CountryCodePickerViewController.Country, rhs: CountryCodePickerViewController.Country) -> Bool in
                lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            })
    }

}

extension Container {

    var phoneNumberUtility: Factory<PhoneNumberUtility> {
        self { () -> PhoneNumberUtility in
            PhoneNumberUtility()
        }
    }

}

#endif
