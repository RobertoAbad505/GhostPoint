//
//  HomeView.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/29/26.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        VStack(alignment: .center) {
            Text("~ GHOST POINT ~")
                .font(.title)
            Text("we l c o m e")
                .font(.subheadline)
            Spacer()
            Button(action: {
                
            }, label: {
                Text("Start demo")
            })
        }
        .padding()
    }
}

#Preview {
    HomeView()
}
