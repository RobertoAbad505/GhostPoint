//
//  GestureDetector.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/31/26.
//
import Foundation

struct GestureDetector {

    func detect(from hand: HandGestureState) -> HandGesture {

        let fingers = [
            hand.thumb,
            hand.index,
            hand.middle,
            hand.ring,
            hand.little
        ]

        // Check whether we have enough information.
        guard !fingers.contains(.unknown) else {
            return .indeterminate
        }

        // Finger gun configuration.
        let isFingerGun =
            hand.thumb == .extended &&
            hand.index == .extended &&
            hand.middle == .curled &&
            hand.ring == .curled &&
            hand.little == .curled

        if isFingerGun {
            return .fingerGun
        }

        return .none
    }
}
