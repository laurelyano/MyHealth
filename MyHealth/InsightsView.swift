import SwiftUI

// InsightsView sends your health data to the Claude API
// and gets back personalized AI-powered recommendations
struct InsightsView: View {
    
    @EnvironmentObject var healthManager: HealthKitManager
    
    // Holds the AI-generated insight text
    @State private var insightText: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Header
                    Text("AI-powered analysis of your activity patterns")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    
                    // Generate button
                    Button(action: fetchInsights) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text(isLoading ? "Analyzing..." : "Generate Insights")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                        .padding(.horizontal)
                    }
                    .disabled(isLoading)
                    
                    // Loading indicator
                    if isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                                .scaleEffect(1.3)
                            Spacer()
                        }
                        .padding()
                    }
                    
                    // Error message
                    if let error = errorMessage {
                        Text("⚠️ \(error)")
                            .foregroundColor(.red)
                            .font(.footnote)
                            .padding(.horizontal)
                    }
                    
                    // AI Insight result card
                    if !insightText.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .foregroundColor(.purple)
                                Text("Your Health Insights")
                                    .font(.headline)
                            }
                            
                            Divider()
                            
                            Text(insightText)
                                .font(.body)
                                .lineSpacing(6)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 4)
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle("AI Insights")
        }
    }
    
    // MARK: - Call Claude API
    func fetchInsights() {
        isLoading = true
        insightText = ""
        errorMessage = nil
        
        // Build a summary of the user's health data to send to Claude
        let healthSummary = """
        Here is a summary of my recent activity data from Apple Health:
        
        Today:
        - Steps: \(Int(healthManager.steps).formatted())
        - Active Calories: \(Int(healthManager.activeCalories)) kcal
        - Exercise Time: \(Int(healthManager.exerciseMinutes)) minutes
        
        Last 7 Days (daily steps):
        \(healthManager.weeklySteps.map { "\($0.dayLabel): \(Int($0.value).formatted()) steps" }.joined(separator: "\n"))
        
        My daily step goal is 10,000 steps.
        
        Please provide:
        1. A brief analysis of my activity patterns
        2. 2-3 specific, actionable recommendations to improve
        3. One motivational insight based on my data
        
        Keep your response friendly, concise, and encouraging.
        """
        
        // Call the Claude API
        Task {
            do {
                let url = URL(string: "https://api.anthropic.com/v1/messages")!
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                // NOTE: Replace "YOUR_API_KEY" with your actual Anthropic API key
                // In production, NEVER hardcode keys — use a backend server instead
                request.setValue("YOUR_API_KEY", forHTTPHeaderField: "x-api-key")
                request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
                
                let body: [String: Any] = [
                    "model": "claude-sonnet-4-20250514",
                    "max_tokens": 1000,
                    "messages": [
                        ["role": "user", "content": healthSummary]
                    ]
                ]
                
                request.httpBody = try JSONSerialization.data(withJSONObject: body)
                
                let (data, _) = try await URLSession.shared.data(for: request)
                
                // Parse the response
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let content = json["content"] as? [[String: Any]],
                   let firstBlock = content.first,
                   let text = firstBlock["text"] as? String {
                    DispatchQueue.main.async {
                        self.insightText = text
                        self.isLoading = false
                    }
                } else {
                    throw NSError(domain: "ParseError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Could not parse response"])
                }
                
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}
