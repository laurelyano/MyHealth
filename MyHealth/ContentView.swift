//
//  ContentView.swift
//  MyHealth
//
//  Created by Laurel Yano on 2/26/26.
//

import SwiftUI

// ContentView is the root of your app.
// It sets up a tab bar with 4 sections.
struct ContentView: View {
    
    // Create one shared HealthKitManager that all views can access
    @StateObject var healthManager = HealthKitManager()
    
    var body: some View {
        TabView {
            
            // Tab 1: Dashboard
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "heart.fill")
                }
            
            // Tab 2: Trends
            TrendsView()
                .tabItem {
                    Label("Trends", systemImage: "chart.line.uptrend.xyaxis")
                }
            
            // Tab 3: AI Insights
            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "sparkles")
                }
            
            // Tab 4: Goals
            GoalsView()
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
        }
        // Pass the health manager to all child views via environment
        .environmentObject(healthManager)
        .onAppear {
            // Request HealthKit permission when the app first opens
            healthManager.requestAuthorization()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
