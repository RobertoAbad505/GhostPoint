//
//  ARSessionManager.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//

import Foundation
import Combine
import ARKit
import RealityKit

@MainActor
final class ARSessionManager: NSObject, ObservableObject {
    
    @Published private(set) var state: ARSessionState = .idle
    private weak var arView: ARView?
    private weak var handPoseDetector: HandPoseDetector?
    
    func startSession(using arView: ARView, handPoseDetector: HandPoseDetector) {
        
        guard ARWorldTrackingConfiguration.isSupported else {
            state = .failed("World tracking is not supported on this device.")
            return
        }
        
        self.arView = arView
        self.handPoseDetector = handPoseDetector
        
        arView.session.delegate = self
        
        state = .initializing
        
        //initial configuration
        let configuration = ARWorldTrackingConfiguration()
        configuration.worldAlignment = .gravity
        
        //start the AR Session
        arView.session.run(
            configuration,
            options: [.resetTracking, .removeExistingAnchors]
        )
    }
    
    func stopSession() {
        arView?.session.pause()
        arView?.session.delegate = nil
        
        handPoseDetector?.reset()
        handPoseDetector = nil

        arView = nil
        state = .idle
    }
    func updateTrackingState(_ trackingState: ARCamera.TrackingState) {

        switch trackingState {

        case .normal:
            state = .tracking

        case .notAvailable:
            state = .initializing

        case .limited(let reason):
            state = .limited(reason)
        }
    }

    func markInterrupted() {
        state = .interrupted
    }

    func markInterruptionEnded() {
        state = .initializing
    }

    func markFailed(_ error: Error) {
        state = .failed(error.localizedDescription)
    }
    func processFrame(_ frame: ARFrame) {
        handPoseDetector?.process(frame: frame)
    }
}
