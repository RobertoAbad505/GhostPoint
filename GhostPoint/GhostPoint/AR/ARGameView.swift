//
//  ARGameView.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//

import SwiftUI
import RealityKit
import ARKit

struct ARGameView: UIViewRepresentable {
    
    @ObservedObject var sessionManager: ARSessionManager
    let handPoseDetector: HandPoseDetector
    
    func makeUIView(context: Context) -> some UIView {
        let arView = ARView(
            frame: .zero,
            cameraMode: .ar,
            automaticallyConfigureSession: false
        )
        
        DispatchQueue.main.async {
                sessionManager.startSession(using: arView, handPoseDetector: handPoseDetector)
        }
        return arView
    }
    
    func updateUIView(_ uiView: UIViewType, context: Context) {
        return
    }
    
    static func dismantleUIView(_ uiView: ARView, coordinator: ()) {
        uiView.session.pause()
    }
    
}
