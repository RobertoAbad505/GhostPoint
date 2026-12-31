//
//  GameView.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/29/26.
//

import SwiftUI

struct GameView: View {
    
    @StateObject private var sessionManager = ARSessionManager()
    @StateObject private var handPoseDetector = HandPoseDetector()
    
    var body: some View {
        ZStack {
            ARGameView(
                sessionManager: sessionManager,
                handPoseDetector: handPoseDetector
            )
            HandSkeletonView(landmarks: handPoseDetector.landmarks)
        }
        .ignoresSafeArea()
        .onDisappear {
            sessionManager.stopSession()
        }
    }
    
    var statusMonitor: some View {
        VStack {
            Text("~ GHOST POINT ~")
                .font(.title)
            handTrackingStatus
        }
        .bold()
        .padding()
        .foregroundStyle(.white)
    }
    
    private var handTrackingStatus: some View {
        VStack {
            Text(
                handPoseDetector.isHandDetected ? "HAND DETECTED":"Searching for hand...."
            )
            .foregroundStyle(handPoseDetector.isHandDetected ? .green:.orange)
            
            Text("Landmakrs: \(handPoseDetector.landmarks.count)")
                .foregroundStyle(.white)
            
            if let error = handPoseDetector.errorMessage {
                Text(error)
                    .foregroundStyle(.red)
            }
        }
        .font(.caption)
    }
}

#Preview {
    GameView()
}
