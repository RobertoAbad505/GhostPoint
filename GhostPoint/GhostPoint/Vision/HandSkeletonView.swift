//
//  HandSkeletonView.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//

import SwiftUI
import Vision

struct HandSkeletonView: View {
    let landmarks: [HandLandmark]
    
    private let connections: [(VNHumanHandPoseObservation.JointName,
                               VNHumanHandPoseObservation.JointName)] = [
                                
                                //THUMB
                                (.wrist, .thumbCMC),
                                (.thumbCMC, .thumbMP),
                                (.thumbMP, .thumbIP),
                                (.thumbIP, .thumbTip),
                                
                                //INDEX FINGER
                                (.wrist, .indexMCP),
                                (.indexMCP, .indexPIP),
                                (.indexPIP, .indexDIP),
                                (.indexDIP, .indexTip),
                                
                                
                                //MIDDLE FINGER
                                (.wrist, .middleMCP),
                                (.middleMCP, .middlePIP),
                                (.middlePIP, .middleDIP),
                                (.middleDIP, .middleTip),
                                
                                //RING FINGER
                                (.wrist, .ringMCP),
                                (.ringMCP, .ringPIP),
                                (.ringPIP, .ringDIP),
                                (.ringDIP, .ringTip),
                                
                                
                                //LITTLE FINGER
                                (.wrist, .littleMCP),
                                (.littleMCP, .littlePIP),
                                (.littlePIP, .littleDIP),
                                (.littleDIP, .littleTip)
                               ]
    var body: some View {
        Canvas { context, size in
            
            let points = Dictionary(
                uniqueKeysWithValues: landmarks.map {
                    ($0.id, CGPoint(
                        x: $0.x * size.width,
                        y: (1 - $0.y) * size.height
                    ))
                }
            )
            
            //Draw bones
            for (start, end) in connections {
                guard
                    let startPoint = points[String(describing: start)],
                    let endPoint = points[String(describing: end)]
                else {
                    continue
                }
                
                var path = Path()
                path.move(to: startPoint)
                path.addLine(to: endPoint)
                
                context.stroke(path, with: .color(.green), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                
            }
            
            ////DRAW JOINTS
            for point in points.values {
                let rect = CGRect(
                    x: point.x - 5,
                    y: point.y - 5,
                    width: 10,
                    height: 10
                )
                context.fill(Path(ellipseIn: rect), with: .color(.white))
            }
            
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    HandSkeletonView(landmarks: [])
}
