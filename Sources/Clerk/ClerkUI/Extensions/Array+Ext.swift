//
//  Array+Ext.swift
//  Clerk
//
//  Created by Mike Pitre on 6/25/25.
//

#if os(iOS)

import Foundation

extension Array where Element == String {
    func sortedByPriority(_ priorityOrder: [String]) -> [String] {
        return self.sorted { (first: String, second: String) -> Bool in
            let firstPriority: Int = priorityOrder.firstIndex(of: first) ?? Int.max
            let secondPriority: Int = priorityOrder.firstIndex(of: second) ?? Int.max
            return firstPriority < secondPriority
        }
    }
}

#endif
