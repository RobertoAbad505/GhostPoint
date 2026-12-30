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
            header
            Spacer()
            Button(action: {
                
            }, label: {
                Label("START", systemImage: "gamecontroller")
                    .bold()
                    .foregroundStyle(.black)
            })
            .padding()
            .frame(maxWidth: .infinity)
            .glassEffect()
            Spacer()
        }
        .padding()
        .background(Image("backgroundImg").scaledToFill())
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
}

#Preview {
    HomeView()
}
