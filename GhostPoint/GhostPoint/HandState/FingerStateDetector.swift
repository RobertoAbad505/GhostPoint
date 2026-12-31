//
//  FingerStateDetector.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/31/26.
//

import Foundation
import Vision

struct FingerStateDetector {
    
    // MARK: - Configuration
    
    private let extendedThreshold: Double = 150
    private let curledThreshold: Double = 125
    
    private let thumbExtendedAngleThreshold: Double = 145
    private let thumbCurledAngleThreshold: Double = 120

    private let thumbExtendedDistanceThreshold: Double = 0.35
    private let thumbCurledDistanceThreshold: Double = 0.20
    
    //MARK: - Public API
    
    func detect(from landmarks: [HandLandmark]) -> HandGestureState {
        let points = Dictionary(
            uniqueKeysWithValues: landmarks.map {
                ($0.id, $0)
            }
        )
        
        return HandGestureState(
            thumb: classifyThumb(points),
            index: classifyFinger(
                points,
                mcp: .indexMCP,
                pip: .indexPIP,
                dip: .indexDIP,
                tip: .indexTip
            ),
            middle: classifyFinger(
                points,
                mcp: .middleMCP,
                pip: .middlePIP,
                dip: .middleDIP,
                tip: .middleTip
            ),
            ring:classifyFinger(
                points,
                mcp: .ringMCP,
                pip: .ringPIP,
                dip: .ringDIP,
                tip: .ringTip
            ),
            little: classifyFinger(
                points,
                mcp: .littleMCP,
                pip: .littlePIP,
                dip: .littleDIP,
                tip: .littleTip
            )
        )
    }
    
    // MARK: - Finger Classification
    
    private func classifyFinger(
        _ points: [String: HandLandmark],
        mcp: VNHumanHandPoseObservation.JointName,
        pip: VNHumanHandPoseObservation.JointName,
        dip: VNHumanHandPoseObservation.JointName,
        tip: VNHumanHandPoseObservation.JointName
    ) -> FingerState {
        
        guard
            let mcpPoint = points[String(describing: mcp)],
            let pipPoint = points[String(describing: pip)],
            let dipPoint = points[String(describing: dip)],
            let tipPoint = points[String(describing: tip)]
        else {
            return .unknown
        }
        guard
            let pipAngle = calculateAngle(
                first: mcpPoint,
                vertex: pipPoint,
                last: dipPoint
            ),
            let dipAngle = calculateAngle(
                first: pipPoint,
                vertex: dipPoint,
                last: tipPoint
            )
        else {
            return .unknown
        }
        
        let averageAngle = (pipAngle + dipAngle) / 2
        
        if averageAngle >= extendedThreshold {
            return .extended
        }
        
        if averageAngle <= curledThreshold {
            return .curled
        }
        
        return .unknown
    }
    
    //MARK: - GEOMETRY
    
    private func calculateAngle(
        first: HandLandmark,
        vertex: HandLandmark,
        last: HandLandmark
    ) -> Double? {
        
        let vectorA = CGPoint(
            x: first.x - vertex.x,
            y: first.y - vertex.y
        )
        
        let vectorB = CGPoint(
            x: last.x - vertex.x,
            y: last.y - vertex.y
        )
        
        let dotProduct = vectorA.x * vectorB.x + vectorA.y * vectorB.y
        
        let magnitudeA = hypot(vectorA.x, vectorA.y)
        let magnitudeB = hypot(vectorB.x, vectorB.y)
        
        guard magnitudeA > 0.0001, magnitudeB > 0.0001 else {
            return nil
        }
        
        let cosine = dotProduct / (magnitudeA * magnitudeB)
        
        let clampedCosine = min(1, max(-1, cosine))
        
        return acos(clampedCosine) * 180 / .pi
    }
    
    //MARK: - Thumb classification due to different angles and anatomic shape
    private func classifyThumb(
        _ points: [String: HandLandmark]
    ) -> FingerState {

        guard
            let cmc = points[String(describing: VNHumanHandPoseObservation.JointName.thumbCMC)],
            let mp = points[String(describing: VNHumanHandPoseObservation.JointName.thumbMP)],
            let ip = points[String(describing: VNHumanHandPoseObservation.JointName.thumbIP)],
            let tip = points[String(describing: VNHumanHandPoseObservation.JointName.thumbTip)],
            let indexMCP = points[String(describing: VNHumanHandPoseObservation.JointName.indexMCP)],
            let wrist = points[String(describing: VNHumanHandPoseObservation.JointName.wrist)],
            let middleMCP = points[String(describing: VNHumanHandPoseObservation.JointName.middleMCP)]
        else {
            return .unknown
        }

        // Calculate thumb joint angles
        guard
            let mpAngle = calculateAngle(
                first: cmc,
                vertex: mp,
                last: ip
            ),
            let ipAngle = calculateAngle(
                first: mp,
                vertex: ip,
                last: tip
            )
        else {
            return .unknown
        }

        let averageAngle = (mpAngle + ipAngle) / 2

        // Calculate normalized thumb separation
        let thumbDistance = distance(tip, indexMCP)
        let palmLength = distance(wrist, middleMCP)

        guard palmLength > 0.0001 else {
            return .unknown
        }

        let normalizedDistance = thumbDistance / palmLength
        
        
        print("Thumb MP angle: \(mpAngle)")
        print("Thumb IP angle: \(ipAngle)")
        print("Thumb normalized distance: \(normalizedDistance)")

        // Classify thumb
        if averageAngle >= thumbExtendedAngleThreshold &&
           normalizedDistance >= thumbExtendedDistanceThreshold {
            return .extended
        }

        if averageAngle <= thumbCurledAngleThreshold ||
           normalizedDistance <= thumbCurledDistanceThreshold {
            return .curled
        }

        return .unknown
    }
    
    private func distance(
        _ first: HandLandmark,
        _ second: HandLandmark
    ) -> Double {

        let dx = first.x - second.x
        let dy = first.y - second.y

        return hypot(dx, dy)
    }
}
