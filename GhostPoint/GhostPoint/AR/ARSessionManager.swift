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
final class ARSessionManager: ObservableObject {
    
    @Published private(set) var isSessionRunning = false
    @Published private(set) var errorMessage: String?
    
    func startSession(using arView: ARView) {
        
        guard ARWorldTrackingConfiguration.isSupported else {
            errorMessage = "World tracking is not supported on this device."
            return
        }
        
        let configuration = ARWorldTrackingConfiguration()
        
        //initial configuration
        configuration.worldAlignment = .gravity
        
        //start the AR Session
        arView.session.run(
            configuration,
            options: [.resetTracking, .removeExistingAnchors]
        )
        
        isSessionRunning = true
        errorMessage = nil
    }
    
    func stopSession(using arView: ARView) {
        arView.session.pause()
        isSessionRunning = false
    }
    
    func clearError() {
        errorMessage = nil
    }
    
}
