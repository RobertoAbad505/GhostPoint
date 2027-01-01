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
    @State private var audioService = AudioService()
    
    var body: some View {
        ZStack {
            ARGameView(
                sessionManager: sessionManager,
                handPoseDetector: handPoseDetector
            )
            HandSkeletonView(landmarks: handPoseDetector.landmarks)
            statusMonitor
        }
        .onAppear {
            do {
                try audioService.prepareSound(
                    named: "gunHandling",
                    withExtension: "mp3"
                )
            } catch {
                print("Audio preparation error: \(error.localizedDescription)")
            }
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
            if sessionManager.placementState == .candidateFound {
                Button("Place Target") {
                    sessionManager.placeTarget()
                }
            }
            Text("Placement: \(sessionManager.placementState.description)")
            handTrackingStatus
                .bold()
                .padding()
        }
        .foregroundStyle(.white)
        .padding(.vertical)
        .onChange(of: handPoseDetector.landmarks) { _, newLandmarks in
            gestureController.process(landmarks: newLandmarks)
        }
        .onChange(of: gestureController.gesture) { oldGesture, newGesture in
            guard oldGesture != .fingerGun,
                  newGesture == .fingerGun else {
                return
            }

            do {
                try audioService.playSound(
                    named: "gunHandling",
                    withExtension: "mp3"
                )
            } catch {
                print("Audio playback error: \(error.localizedDescription)")
            }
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
