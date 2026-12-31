//
//  HandGestureController.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/31/26.
//
import Foundation
import Combine

@MainActor
final class HandGestureController: ObservableObject {
    
    @Published private(set) var gesture: HandGesture = .noHand
    @Published private(set) var fingerStates: HandGestureState?
    
    private let fingerStateDetector = FingerStateDetector()
    private let gestureDetector = GestureDetector()

    func process(landmarks: [HandLandmark]) {
        
        //no usable hand landmarks
        guard !landmarks.isEmpty else {
            fingerStates = nil
            gesture = .noHand
            return
        }
        
        let detectedFingerStates = fingerStateDetector.detect(from: landmarks)
        fingerStates = detectedFingerStates
        gesture = gestureDetector.detect(from: detectedFingerStates)
    }
    
    func reset() {
        fingerStates = nil
        gesture = .noHand
    }
    
    
}
