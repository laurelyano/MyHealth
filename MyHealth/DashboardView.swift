import SwiftUI

// DashboardView shows today's key activity stats at a glance
struct DashboardView: View {
    
    // Access the shared HealthKitManager from the environment
    @EnvironmentObject var healthManager: HealthKitManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Greeting header
                    HStack {
                        VStack(alignment: .leading) {
                            Text(greetingText())
                                .font(.title2)
                                .foregroundColor(.secondary)
                            Text("Here's your activity today")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    // Steps card — big and prominent
                    StatCardLarge(
                        title: "Steps",
                        value: Int(healthManager.steps).formatted(),
                        subtitle: "Goal: 10,000",
                        progress: min(healthManager.steps / 10000, 1.0),
                        color: .blue,
                        icon: "figure.walk"
                    )
                    
                    // Two smaller cards side by side
                    HStack(spacing: 16) {
                        StatCardSmall(
                            title: "Calories",
                            value: "\(Int(healthManager.activeCalories))",
                            unit: "kcal",
                            icon: "flame.fill",
                            color: .orange
                        )
                        StatCardSmall(
                            title: "Exercise",
                            value: "\(Int(healthManager.exerciseMinutes))",
                            unit: "min",
                            icon: "bolt.fill",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
                    // Refresh button
                    Button(action: {
                        healthManager.fetchTodayData()
                    }) {
                        Label("Refresh", systemImage: "arrow.clockwise")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 4)
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle("HealthSync")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // Returns a greeting based on the time of day
    func greetingText() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning 🌅"
        case 12..<17: return "Good afternoon ☀️"
        case 17..<21: return "Good evening 🌇"
        default: return "Good night 🌙"
        }
    }
}

// MARK: - Reusable Card Components

// Large stat card with a progress bar (used for steps)
struct StatCardLarge: View {
    let title: String
    let value: String
    let subtitle: String
    let progress: Double
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(0.2))
                        .frame(height: 10)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color)
                        .frame(width: geo.size.width * progress, height: 10)
                }
            }
            .frame(height: 10)
            
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
    }
}

// Small stat card (used for calories & exercise)
struct StatCardSmall: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 4)
    }
}
