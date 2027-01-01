//
//  SurfaceCandidate.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 1/1/27.
//
import ARKit

struct SurfaceCandidate: Identifiable {
    let id: UUID
    let classification: ARPlaneAnchor.Classification
    let width: Float
    let depth: Float
    let center: SIMD3<Float>
    let transform: simd_float4x4

    var area: Float {
        width * depth
    }
}
