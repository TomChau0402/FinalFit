//
//  FinalFitApp.swift
//  FinalFit Watch App
import SwiftUI
import Combine

@main
struct FinalFitApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        TabView {
            GlanceView()
                .tabItem {
                    Image(systemName: "heart.text.square")
                    Text("Overview")
                }
            
            StepsDetailView()
                .tabItem {
                    Image(systemName: "figure.walk")
                    Text("Steps")
                }
            
            HeartDetailView()
                .tabItem {
                    Image(systemName: "heart")
                    Text("Heart")
                }
        }
        .accentColor(.red)
    }
}

