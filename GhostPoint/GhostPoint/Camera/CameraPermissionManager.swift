//
//  CameraPermissionManager.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/29/26.
//

import AVFoundation
import Combine

@MainActor
final class CameraPermissionManager: ObservableObject {
    
    @Published private(set) var authorizationStatus: AVAuthorizationStatus
    
    init() {
        self.authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    }
    
    func requestAccess() async -> Bool {
        let currentStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch currentStatus {
        case .authorized:
            authorizationStatus = .authorized
            return true
            
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            
            authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
            return granted
            
        case .restricted, .denied:
            authorizationStatus = currentStatus
            return false
        @unknown default:
            authorizationStatus = currentStatus
            return false
        }
    }
    
    func refreshStatus() {
        authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    }
}

