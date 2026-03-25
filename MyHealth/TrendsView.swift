import SwiftUI
import Charts  // Apple's native chart framework (iOS 16+)

// TrendsView shows a 7-day step count bar chart
struct TrendsView: View {
    
    @EnvironmentObject var healthManager: HealthKitManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    // Weekly Steps Chart
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Steps This Week")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        // Summary stats
                        HStack(spacing: 24) {
                            TrendStat(label: "Avg/Day", value: avgSteps())
                            TrendStat(label: "Total", value: totalSteps())
                            TrendStat(label: "Best Day", value: bestDay())
                        }
                        .padding(.horizontal)
                        
                        // Bar chart using Swift Charts
                        if healthManager.weeklySteps.isEmpty {
                            // Show a loading placeholder if data isn't ready
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray5))
                                .frame(height: 200)
                                .overlay(Text("Loading data...").foregroundColor(.secondary))
                                .padding(.horizontal)
                        } else {
                            Chart(healthManager.weeklySteps) { day in
                                BarMark(
                                    x: .value("Day", day.dayLabel),
                                    y: .value("Steps", day.value)
                                )
                                .foregroundStyle(
                                    // Highlight today's bar in blue
                                    isToday(day.date) ? Color.blue : Color.blue.opacity(0.4)
                                )
                                .cornerRadius(6)
                            }
                            // Draw a goal line at 10,000 steps
                            .chartOverlay { proxy in
                                GeometryReader { geo in
                                    if let yPos = proxy.position(forY: 10000) {
                                        Path { path in
                                            path.move(to: CGPoint(x: 0, y: geo.size.height - yPos))
                                            path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height - yPos))
                                        }
                                        .stroke(Color.red.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                                    }
                                }
                            }
                            .frame(height: 200)
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 4)
                            .padding(.horizontal)
                        }
                        
                        Text("Red dashed line = 10,000 step goal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle("Trends")
            .onAppear {
                healthManager.fetchWeeklySteps()
            }
        }
    }
    
    // MARK: - Helper calculations
    
    func avgSteps() -> String {
        guard !healthManager.weeklySteps.isEmpty else { return "—" }
        let avg = healthManager.weeklySteps.map(\.value).reduce(0, +) / Double(healthManager.weeklySteps.count)
        return Int(avg).formatted()
    }
    
    func totalSteps() -> String {
        let total = healthManager.weeklySteps.map(\.value).reduce(0, +)
        return Int(total).formatted()
    }
    
    func bestDay() -> String {
        let best = healthManager.weeklySteps.max(by: { $0.value < $1.value })?.value ?? 0
        return Int(best).formatted()
    }
    
    func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
}

// Small summary stat widget used inside TrendsView
struct TrendStat: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
        }
    }
}
