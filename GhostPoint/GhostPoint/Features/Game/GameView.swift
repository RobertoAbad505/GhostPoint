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
    private let fingerStateDetector = FingerStateDetector()
    
    private var handGestureState: HandGestureState {
        fingerStateDetector.detect(
            from: handPoseDetector.landmarks
        )
    }
    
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
        }
        .bold()
        .padding()
        .foregroundStyle(.white)
    }
    
    private var handTrackingStatus: some View {
        VStack {
            
            //HAND DETECTION
//            Text(
//                handPoseDetector.isHandDetected ? "HAND DETECTED":"Searching for hand...."
//            )
//            .foregroundStyle(handPoseDetector.isHandDetected ? .green:.orange)
//            
//            Text("Landmakrs: \(handPoseDetector.landmarks.count)")
//                .foregroundStyle(.white)
//            
//            if let error = handPoseDetector.errorMessage {
//                Text(error)
//                    .foregroundStyle(.red)
//            }
            
            //FINGER STATE DETECTION
            VStack(alignment: .leading) {
                Text("Thumb: \(String(describing: handGestureState.thumb))")
                Text("Index: \(String(describing: handGestureState.index))")
                Text("Middle: \(String(describing: handGestureState.middle))")
                Text("Ring: \(String(describing: handGestureState.ring))")
                Text("Little: \(String(describing: handGestureState.little))")
            }
        }
        .font(.caption)
    }
}

#Preview {
    GameView()
}
