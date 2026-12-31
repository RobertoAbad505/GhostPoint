//
//  HandLandmark.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/30/26.
//

struct HandLandmark: Identifiable, Equatable {
    
    let id: String
    let x: Double
    let y: Double
    let condifence: Float
    
    init(id: String, x: Double, y: Double, condifence: Float) {
        self.id = id
        self.x = x
        self.y = y
        self.condifence = condifence
    }
}
