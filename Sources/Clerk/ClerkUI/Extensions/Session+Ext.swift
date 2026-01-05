//
//  Session+Ext.swift
//  Clerk
//
//  Created by Mike Pitre on 5/13/25.
//

#if os(iOS)

import Foundation
import SwiftUI

extension Session {

    @MainActor
    var isThisDevice: Bool {
        id == Clerk.shared.session?.id
    }

}

extension SessionActivity {

    var deviceText: Text {
        if let deviceType: String = deviceType {
            return Text(verbatim: deviceType)
        } else if let isMobile: Bool = isMobile {
            return Text(isMobile ? "Mobile device" : "Desktop device", bundle: .module)
        } else {
            return Text("Unknown device", bundle: .module)
        }
    }

    var deviceImage: Image {
        Image(isMobile == true ? "device-mobile" : "device-desktop", bundle: .module)
    }

    var browserFormatted: String {
        let formatted: String = [browserName, browserVersion].compactMap(\.self).joined(separator: " ")
        return formatted
    }

    var locationFormatted: String {
        let formatted: String = [city, country].compactMap(\.self).joined(separator: ", ")
        return formatted
    }

    var ipAndLocationFormatted: String {
        let formatted: String = [ipAddress, "(\(locationFormatted))"].compactMap(\.self).joined(separator: " ")
        return formatted
    }

}

#endif
