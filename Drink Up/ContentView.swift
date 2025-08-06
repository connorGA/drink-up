//
//  ContentView.swift
//  Drink Up
//
//  Created by Connor Cappello on 8/1/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userManager = UserManager()
    @State private var showingConnectSheet = false
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                HStack {
                    Button("Connect") {
                        showingConnectSheet = true
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
                Spacer()
                
                Button(action: {
                    userManager.sendDrinkReminder()
                }) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.cyan.opacity(0.6)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: min(geometry.size.width * 0.6, 280), height: min(geometry.size.width * 0.6, 280))
                            .shadow(color: .blue.opacity(0.3), radius: 15, x: 0, y: 8)
                        
                        Image(systemName: "drop.fill")
                            .font(.system(size: 80, weight: .light))
                            .foregroundColor(.white)
                    }
                }
                .scaleEffect(userManager.isButtonPressed ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: userManager.isButtonPressed)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            userManager.animateButtonPress()
                        }
                        .onEnded { _ in
                            userManager.sendDrinkReminder()
                        }
                )
                
                Spacer()
                
                VStack(spacing: 8) {
                    if let friendCode = userManager.friendCode {
                        Text("Connected to: \(friendCode)")
                            .foregroundColor(.green)
                            .font(.headline)
                    } else {
                        Text("Not connected to a friend")
                            .foregroundColor(.gray)
                            .font(.subheadline)
                    }
                    
                    Text("Your code: \(userManager.userCode)")
                        .foregroundColor(.secondary)
                        .font(.caption)
                        .padding(.bottom, 20)
                }
            }
        }
        .sheet(isPresented: $showingConnectSheet) {
            ConnectView(userManager: userManager)
        }
        .onAppear {
            userManager.initializeUser()
        }
    }
}

#Preview {
    ContentView()
}
