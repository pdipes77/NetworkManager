//
//  Untitled.swift
//  Food-Community
//
//  Created by Dipesh Pokhrel on 02/12/26.
//
import Foundation
enum NetworkRequestPriority: Int, Comparable {
    case background = 0
    case low = 1
    case medium = 2
    case highest = 3
    case blockOthers = 4

    static func < (lhs: NetworkRequestPriority, rhs: NetworkRequestPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum NetworkError: Error {
    case failed
    case unauthorized
    case invalidResponse
}
