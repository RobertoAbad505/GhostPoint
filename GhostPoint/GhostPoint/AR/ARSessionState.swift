//
//  ARSessionState.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//
import ARKit

enum ARSessionState {
    case idle
    case initializing
    case tracking
    case limited(ARCamera.TrackingState.Reason)
    case interrupted
    case failed(String)
    
    var description: String {

        switch self {

        case .idle:
            return "Idle"

        case .initializing:
            return "Initializing"

        case .tracking:
            return "Tracking Active"

        case .limited(let reason):

            switch reason {

            case .initializing:
                return "Initializing"

            case .excessiveMotion:
                return "Excessive Motion"

            case .insufficientFeatures:
                return "Insufficient Features"

            case .relocalizing:
                return "Relocalizing"

            @unknown default:
                return "Unknown Tracking Issue"
            }

        case .interrupted:
            return "Interrupted"

        case .failed(let message):
            return message
        }
    }
    var isReady: Bool {
        if case .tracking = self {
            return true
        }

        return false
    }
}
