//
//  ARSessionManager+Delegate.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//

import ARKit

extension ARSessionManager: ARSessionDelegate {

    nonisolated func session(
        _ session: ARSession,
        cameraDidChangeTrackingState camera: ARCamera
    ) {
        let trackingState = camera.trackingState

        Task { @MainActor [weak self] in
            self?.updateTrackingState(trackingState)
        }
    }

    nonisolated func sessionWasInterrupted(_ session: ARSession) {
        Task { @MainActor [weak self] in
            self?.markInterrupted()
        }
    }

    nonisolated func sessionInterruptionEnded(_ session: ARSession) {
        Task { @MainActor [weak self] in
            self?.markInterruptionEnded()
        }
    }

    nonisolated func session(
        _ session: ARSession,
        didFailWithError error: Error
    ) {
        Task { @MainActor [weak self] in
            self?.markFailed(error)
        }
    }
    
    nonisolated func session(_ session: ARSession, didUpdate frame: ARFrame) {
        //FORWARD frame to a dedicated processor.
        Task { @MainActor [weak self] in
            self?.processFrame(frame)
        }
    }
    nonisolated func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        Task { @MainActor [weak self] in
            self?.handleAddedAnchors(anchors)
        }
    }

    nonisolated func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        Task { @MainActor [weak self] in
            self?.handleUpdatedAnchors(anchors)
        }
    }

    nonisolated func session(_ session: ARSession, didRemove anchors: [ARAnchor]) {
        Task { @MainActor [weak self] in
            self?.handleRemovedAnchors(anchors)
        }
    }
}


