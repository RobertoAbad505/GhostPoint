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
    
    @Published private(set) var placementState: PlacementState = .searching
    @Published private(set) var state: ARSessionState = .idle
    private weak var arView: ARView?
    private weak var handPoseDetector: HandPoseDetector?
    
    private var detectedPlaneAnchors: [UUID: AnchorEntity] = [:]
    private var floorPlaneAnchors: [UUID: ARPlaneAnchor] = [:]
    private var floorMarker: ModelEntity?
    private var floorMarkerAnchorID: UUID?
    private var bestFloorCandidate: ARPlaneAnchor? {
        floorPlaneAnchors.values.max {
            ($0.extent.x * $0.extent.z) <
            ($1.extent.x * $1.extent.z)
        }
    }
    
    private var targetEntity: Entity?
    private var targetAnchorID: UUID?
    
    var material = SimpleMaterial(
        color: .cyan.withAlphaComponent(0.25),
        isMetallic: false
    )
    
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
        configuration.planeDetection = [.horizontal]
        
        //start the AR Session
        arView.session.run(
            configuration,
            options: [.resetTracking, .removeExistingAnchors]
        )
    }
    
    func stopSession() {
        arView?.session.pause()
        arView?.session.delegate = nil

        //anchor detection
        for anchor in detectedPlaneAnchors.values {
            arView?.scene.removeAnchor(anchor)
        }
        detectedPlaneAnchors.removeAll()
        floorPlaneAnchors.removeAll()
        floorMarker = nil
        floorMarkerAnchorID = nil
        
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

//floor management
extension ARSessionManager {
    func updatePlane(_ planeAnchor: ARPlaneAnchor, in arView: ARView) {
        let planeEntity: ModelEntity

        if let existingAnchor = detectedPlaneAnchors[planeAnchor.identifier],
           let existingEntity = existingAnchor.findEntity(named: "PlaneVisualization") as? ModelEntity {

            planeEntity = existingEntity

            planeEntity.model?.mesh = MeshResource.generatePlane(
                width: planeAnchor.extent.x,
                depth: planeAnchor.extent.z
            )

        } else {
            let anchor = AnchorEntity(anchor: planeAnchor)
            
            planeEntity = ModelEntity(
                mesh: MeshResource.generatePlane(
                    width: planeAnchor.extent.x,
                    depth: planeAnchor.extent.z
                ),
                materials: [material]
            )

            planeEntity.name = "PlaneVisualization"

            anchor.addChild(planeEntity)
            arView.scene.addAnchor(anchor)

            detectedPlaneAnchors[planeAnchor.identifier] = anchor
        }

        planeEntity.position = SIMD3<Float>(
            planeAnchor.center.x,
            0,
            planeAnchor.center.z
        )
    }
    func removePlane(_ planeAnchor: ARPlaneAnchor, from arView: ARView) {
        guard let anchor = detectedPlaneAnchors.removeValue(
            forKey: planeAnchor.identifier
        ) else {
            return
        }

        arView.scene.removeAnchor(anchor)
    }
    
    
    func handleAddedAnchors(_ anchors: [ARAnchor]) {
        guard let arView else { return }

        for planeAnchor in anchors.compactMap({ $0 as? ARPlaneAnchor })
        where planeAnchor.alignment == .horizontal {
            inspectPlane(planeAnchor)
            updatePlane(planeAnchor, in: arView)
            evaluateFloorCandidate(planeAnchor)
        }
    }

    func handleUpdatedAnchors(_ anchors: [ARAnchor]) {
        guard let arView else { return }

        for planeAnchor in anchors.compactMap({ $0 as? ARPlaneAnchor })
        where planeAnchor.alignment == .horizontal {
            updatePlane(planeAnchor, in: arView)
            evaluateFloorCandidate(planeAnchor)
        }
    }

    func handleRemovedAnchors(_ anchors: [ARAnchor]) {
        guard let arView else { return }

        for planeAnchor in anchors.compactMap({ $0 as? ARPlaneAnchor }) {
            removePlane(planeAnchor, from: arView)
            removeFloorCandidate(planeAnchor)
        }
    }
    func removeFloorCandidate(_ planeAnchor: ARPlaneAnchor) {
        floorPlaneAnchors.removeValue(forKey: planeAnchor.identifier)
    }
    func inspectPlane(_ planeAnchor: ARPlaneAnchor) {
        let classification = planeAnchor.classification

        print("""
        -------- AR PLANE --------
        ID: \(planeAnchor.identifier)
        Classification: \(classification)
        Width: \(planeAnchor.extent.x)
        Depth: \(planeAnchor.extent.z)
        Center: \(planeAnchor.center)
        --------------------------
        """)
    }
    func evaluateFloorCandidate(_ planeAnchor: ARPlaneAnchor) {
        guard planeAnchor.classification == .floor else {
            let wasRemoved = floorPlaneAnchors.removeValue(
                forKey: planeAnchor.identifier
            ) != nil

            if wasRemoved {
                updateFloorMarker()
            }

            return
        }

        let previousBestID = bestFloorCandidate?.identifier

        floorPlaneAnchors[planeAnchor.identifier] = planeAnchor

        let currentBestID = bestFloorCandidate?.identifier

        if previousBestID != currentBestID {
            updateFloorMarker()
        }

        if floorPlaneAnchors[planeAnchor.identifier] != nil,
           previousBestID != currentBestID {
            print("Best floor candidate changed: \(currentBestID?.uuidString ?? "None")")
        }
        
        if placementState == .searching {
            placementState = .candidateFound
        }
    }
}

extension ARSessionManager {

    func updateFloorMarker() {
        guard let bestFloorCandidate,
              let floorAnchor = detectedPlaneAnchors[
                  bestFloorCandidate.identifier
              ] else {
            floorMarker?.removeFromParent()
            floorMarker = nil
            floorMarkerAnchorID = nil
            return
        }

        if floorMarkerAnchorID != bestFloorCandidate.identifier {
            floorMarker?.removeFromParent()

            let marker = ModelEntity(
                mesh: .generateSphere(radius: 0.04),
                materials: [
                    SimpleMaterial(color: .orange, isMetallic: false)
                ]
            )

            marker.name = "FloorMarker"
            floorAnchor.addChild(marker)

            floorMarker = marker
            floorMarkerAnchorID = bestFloorCandidate.identifier
        }

        floorMarker?.position = SIMD3<Float>(
            bestFloorCandidate.center.x,
            bestFloorCandidate.center.y + 0.05,
            bestFloorCandidate.center.z
        )
    }
}
extension ARSessionManager {
    //adding targets extension
    
    
    func placeTarget() {
        guard placementState == .candidateFound,
              let bestFloorCandidate,
              let floorAnchor = detectedPlaneAnchors[
                  bestFloorCandidate.identifier
              ] else {
            return
        }

        placementState = .placing

        do {
            let target = try Entity.load(named: "Target_archery")

            let bounds = target.visualBounds(relativeTo: target)
            let modelHeight = bounds.extents.y

            guard modelHeight > 0 else {
                placementState = .candidateFound
                return
            }

            // Initial physical height: 0.8 meters.
            let desiredHeight: Float = 0.8
            let scaleFactor = desiredHeight / modelHeight

            target.scale = SIMD3<Float>(
                repeating: scaleFactor
            )

            // Position the model's lowest point at floor level.
            target.position.y = -bounds.min.y * scaleFactor

            floorAnchor.addChild(target)

            targetEntity = target
            targetAnchorID = bestFloorCandidate.identifier

            placementState = .placed
            
            //remove sphere
            floorMarker?.removeFromParent()
            floorMarker = nil
            floorMarkerAnchorID = nil

        } catch {
            print("Failed to load target: \(error)")
            placementState = .candidateFound
        }
    }
}
