import SwiftUI

// GoalsView lets users set activity goals and tracks their streak
struct GoalsView: View {
    
    @EnvironmentObject var healthManager: HealthKitManager
    
    // AppStorage saves values to UserDefaults automatically
    // so goals persist even after the app is closed
    @AppStorage("stepGoal") var stepGoal: Double = 10000
    @AppStorage("calorieGoal") var calorieGoal: Double = 500
    @AppStorage("exerciseGoal") var exerciseGoal: Double = 30
    @AppStorage("stepStreak") var stepStreak: Int = 0
    
    // Controls whether the goal editing sheet is shown
    @State private var showingEditGoals = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Streak banner
                    StreakBanner(streak: stepStreak)
                        .padding(.horizontal)
                    
                    // Goal progress cards
                    GoalCard(
                        title: "Daily Steps",
                        current: healthManager.steps,
                        goal: stepGoal,
                        unit: "steps",
                        icon: "figure.walk",
                        color: .blue
                    )
                    
                    GoalCard(
                        title: "Active Calories",
                        current: healthManager.activeCalories,
                        goal: calorieGoal,
                        unit: "kcal",
                        icon: "flame.fill",
                        color: .orange
                    )
                    
                    GoalCard(
                        title: "Exercise Time",
                        current: healthManager.exerciseMinutes,
                        goal: exerciseGoal,
                        unit: "min",
                        icon: "bolt.fill",
                        color: .green
                    )
                    
                    // Edit goals button
                    Button("Edit Goals") {
                        showingEditGoals = true
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(14)
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle("Goals")
            // Sheet for editing goals
            .sheet(isPresented: $showingEditGoals) {
                EditGoalsView(
                    stepGoal: $stepGoal,
                    calorieGoal: $calorieGoal,
                    exerciseGoal: $exerciseGoal
                )
            }
            .onAppear {
                // Update streak when view appears
                updateStreak()
            }
        }
    }
    
    // Check if step goal was met today and update streak
    func updateStreak() {
        if healthManager.steps >= stepGoal {
            // In a real app, you'd check if this was already counted today
            // using a stored last-updated date. Simplified here for learning.
            stepStreak = max(stepStreak, 1)
        }
    }
}

// MARK: - Subviews

// Shows a fire emoji streak count
struct StreakBanner: View {
    let streak: Int
    
    var body: some View {
        HStack {
            Text("🔥")
                .font(.largeTitle)
            VStack(alignment: .leading) {
                Text("\(streak)-day streak")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Keep hitting your step goal!")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.orange.opacity(0.12))
        .cornerRadius(16)
    }
}

// A card showing progress toward a single goal
struct GoalCard: View {
    let title: String
    let current: Double
    let goal: Double
    let unit: String
    let icon: String
    let color: Color
    
    var progress: Double { min(current / goal, 1.0) }
    var isComplete: Bool { current >= goal }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
                Spacer()
                if isComplete {
                    Text("✅ Done!")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                }
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(0.15))
                        .frame(height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color)
                        .frame(width: geo.size.width * progress, height: 12)
                        .animation(.easeOut, value: progress)
                }
            }
            .frame(height: 12)
            
            HStack {
                Text("\(Int(current).formatted()) / \(Int(goal).formatted()) \(unit)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
    }
}

// Sheet for editing goal values with sliders
struct EditGoalsView: View {
    @Binding var stepGoal: Double
    @Binding var calorieGoal: Double
    @Binding var exerciseGoal: Double
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Step Goal") {
                    VStack(alignment: .leading) {
                        Text("\(Int(stepGoal).formatted()) steps")
                            .fontWeight(.semibold)
                        Slider(value: $stepGoal, in: 2000...20000, step: 500)
                    }
                }
                Section("Calorie Goal") {
                    VStack(alignment: .leading) {
                        Text("\(Int(calorieGoal)) kcal")
                            .fontWeight(.semibold)
                        Slider(value: $calorieGoal, in: 100...1000, step: 50)
                    }
                }
                Section("Exercise Goal") {
                    VStack(alignment: .leading) {
                        Text("\(Int(exerciseGoal)) minutes")
                            .fontWeight(.semibold)
                        Slider(value: $exerciseGoal, in: 10...120, step: 5)
                    }
                }
            }
            .navigationTitle("Edit Goals")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
