//
//  HandPoseDetector.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//
import Foundation
import Combine
import ARKit

@MainActor
final class HandPoseDetector: ObservableObject {
    
    @Published private(set) var landmarks: [HandLandmark] = []
    @Published private(set) var isHandDetected = false
    @Published private(set) var errorMessage: String?
    
    
    //processing must remain off the main thread
    private let processingQueue = DispatchQueue(
        label: "com.ghostpoint.handpose.processing",
        qos: .userInitiated
    )
    
    private let processingInterval = 1.0 / 15.0
    private var lastProcessedTimestamp: TimeInterval = 0
    
    func process(frame: ARFrame) {
        
        guard frame.timestamp - lastProcessedTimestamp >= processingInterval else {
            return
        }
        
        lastProcessedTimestamp = frame.timestamp
        
        let pixelBuffer = frame.capturedImage
        
        processingQueue.async { [weak self] in
            let request = VNDetectHumanHandPoseRequest()
            request.maximumHandCount = 1
            
            let handler = VNImageRequestHandler(
                cvPixelBuffer: pixelBuffer,
                orientation: .right,
                options: [:]
            )
            
            do {
                try handler.perform([request])
                
                guard let observation = request.results?.first else {
                    Task { @MainActor [weak self] in
                        self?.landmarks = []
                        self?.isHandDetected = false
                        self?.errorMessage = nil
                    }
                    return
                }
                
                let recognizedPoints = try observation.recognizedPoints(.all)
                
                let detectedLandmarks = recognizedPoints.compactMap { joint, point -> HandLandmark? in
                    guard point.confidence > 0.3 else {
                        print("Not enough confidence")
                        return nil
                    }
                    return HandLandmark(id: String(describing: joint), x: Double(point.location.x), y: Double(point.location.y), condifence: point.confidence)
                }
                Task { @MainActor [weak self] in
                    self?.landmarks = detectedLandmarks
                    self?.isHandDetected = !detectedLandmarks.isEmpty
                    self?.errorMessage = nil
                }
            } catch {
                Task { @MainActor [weak self] in
                    self?.errorMessage = error.localizedDescription
                    self?.landmarks = []
                    self?.isHandDetected = false
                }
            }
        }
    }
    
    func reset() {
        landmarks = []
        isHandDetected = false
        errorMessage = nil
        lastProcessedTimestamp = 0
    }
}
