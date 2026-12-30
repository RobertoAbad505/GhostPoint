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
        .alert(
            "AR Session Error",
            isPresented: Binding(
                get: { sessionManager.errorMessage != nil },
                set: { if !$0 { sessionManager.clearError() } }
            )
        ){
            Button("OK", role: .cancel) {}
        } message: {
            Text(sessionManager.errorMessage ?? "")
        }
    }
    
    var hud: some View {
        VStack {
            Text("~ GHOST POINT ~")
                .font(.title)
            Text("we l c o m e")
                .font(.subheadline)
        }
        .bold()
        .padding()
        .foregroundStyle(.white)
    }
}

#Preview {
    GameView()
}
