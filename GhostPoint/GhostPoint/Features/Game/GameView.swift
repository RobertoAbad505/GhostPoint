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
    @StateObject private var gestureController = HandGestureController()
    
    var body: some View {
        ZStack {
            ARGameView(
                sessionManager: sessionManager,
                handPoseDetector: handPoseDetector
            )
            HandSkeletonView(landmarks: handPoseDetector.landmarks)
            statusMonitor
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
            Spacer()
            handTrackingStatus
                .bold()
                .padding()
        }
        .foregroundStyle(.white)
        .padding(.vertical)
        .onChange(of: handPoseDetector.landmarks) { _, newLandmarks in
            gestureController.process(landmarks: newLandmarks)
        }
        .onDisappear {
            sessionManager.stopSession()
            gestureController.reset()
        }
    }
    private var handTrackingStatus: some View {
        VStack {
            //gesture recognition
            Text(gestureDescription)
                .font(.title3)
                .foregroundStyle(.green)
        }
        .font(.caption)
    }
    private var gestureDescription: String {
        switch gestureController.gesture {
        case .noHand:
            return "No Hand Detected"

        case .fingerGun:
            return "Finger Gun"

        case .none:
            return "No Gesture"

        case .indeterminate:
            return "Analyzing..."
        }
    }
}

#Preview {
    GameView()
}
