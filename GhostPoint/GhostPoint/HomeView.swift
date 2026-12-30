//
//  HomeView.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/29/26.
//

import AVFoundation
import SwiftUI
import Combine

struct HomeView: View {
    
    @StateObject private var cameraPermission = CameraPermissionManager()
    @State private var isGamePresented = false
    @State private var showPermissionAlert = false
    
    var body: some View {
        NavigationStack {
            content
        }
    }
    var content: some View {
        VStack(alignment: .center) {
            header
            Spacer()
            startButton
            Spacer()
            navigationLink
        }
        .padding()
        .navigationBarHidden(true)
        .alert("Camera Access Required", isPresented: $showPermissionAlert) {
            if cameraPermission.authorizationStatus == .denied {
                Button(action: {
                    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsURL)
                    }
                }, label: {
                    Label("Open settings", systemImage: "wrench.and.screwdriver")
                })
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(cameraPermission.authorizationStatus == .restricted ? "Camera access is restricted on this device."
                 : "GhostPoint needs camera access to provide the augmented reality experience. Enable it in Settings to continue.")
        }
        .background(Image("backgroundImage").scaledToFit())
    }
    var header: some View {
        VStack {
            Text("~ GHOST POINT ~")
                .font(.title)
            Text("we l c o m e")
                .font(.subheadline)
        }
        .bold()
        .padding()
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
    }
    
    var startButton: some View {
        Button(action: {
            Task {
                await startGame()
            }
        }, label: {
            Label("START", systemImage: "gamecontroller")
                .bold()
                .foregroundStyle(.black)
        })
        .padding()
        .frame(maxWidth: .infinity)
        .glassEffect()
    }
    
    var navigationLink: some View {
        NavigationLink(
            destination: GameView(),
            isActive: $isGamePresented) {
            EmptyView()
        }.hidden()
    }
    
    func startGame() async {
        let granted = await cameraPermission.requestAccess()
        
        if granted {
            isGamePresented = true
        } else {
            showPermissionAlert = true
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
