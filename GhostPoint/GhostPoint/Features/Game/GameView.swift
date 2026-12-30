//
//  GameView.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/29/26.
//

import SwiftUI

struct GameView: View {
    
    @StateObject private var sessionManager = ARSessionManager()
    
    var body: some View {
        ZStack {
            ARGameView(sessionManager: sessionManager)
                .ignoresSafeArea()
            
            hud
            
        }
        .background(.black)
        .onDisappear {
            sessionManager.stopSession()
        }
    }
    
    var hud: some View {
        VStack {
            Text("~ GHOST POINT ~")
                .font(.title)
            trackingStatus
        }
        .bold()
        .padding()
        .foregroundStyle(.white)
    }
    
    private var trackingStatus: some View {
        Text(sessionManager.state.description)
            .foregroundStyle(
                sessionManager.state.isReady ? .green : .orange
            )
    }
}

#Preview {
    GameView()
}
