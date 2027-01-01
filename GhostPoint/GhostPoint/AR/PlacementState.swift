//
//  PlacementState.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 1/1/27.
//


enum PlacementState: Equatable {
    case searching
    case candidateFound
    case placing
    case placed
    
    
}
extension PlacementState {
    var description: String {
        switch self {
        case .searching:
            "Scanning environment..."
        case .candidateFound:
            "Surface found"
        case .placing:
            "Placing target..."
        case .placed:
            "Target placed"
        }
    }
}
