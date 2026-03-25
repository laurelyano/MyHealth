import HealthKit
import Foundation

// HealthKitManager is responsible for:
// 1. Requesting permission to read health data
// 2. Fetching activity & fitness data from Apple Health
class HealthKitManager: ObservableObject {
    
    // The main HealthKit store — this is how we talk to Apple Health
    let healthStore = HKHealthStore()
    
    // Published properties automatically update the UI when they change
    @Published var steps: Double = 0
    @Published var activeCalories: Double = 0
    @Published var exerciseMinutes: Double = 0
    @Published var weeklySteps: [DailyData] = []
    @Published var isAuthorized: Bool = false
    
    // The types of health data we want to read
    // You can add more types here later (e.g. heart rate, sleep)
    let readTypes: Set<HKObjectType> = [
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .appleExerciseTime)!,
        HKObjectType.workoutType()
    ]
    
    // MARK: - Request Permission
    func requestAuthorization() {
        // First check that HealthKit is available on this device
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }
        
        // Ask the user for permission to read their health data
        healthStore.requestAuthorization(toShare: nil, read: readTypes) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.isAuthorized = true
                    // Once authorized, fetch all data
                    self.fetchTodayData()
                    self.fetchWeeklySteps()
                } else {
                    print("Authorization failed: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }
    
    // MARK: - Fetch Today's Data
    func fetchTodayData() {
        fetchTodayQuantity(for: .stepCount, unit: .count()) { value in
            self.steps = value
        }
        fetchTodayQuantity(for: .activeEnergyBurned, unit: .kilocalorie()) { value in
            self.activeCalories = value
        }
        fetchTodayQuantity(for: .appleExerciseTime, unit: .minute()) { value in
            self.exerciseMinutes = value
        }
    }
    
    // Generic helper to fetch a single quantity type for today
    private func fetchTodayQuantity(
        for identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        completion: @escaping (Double) -> Void
    ) {
        guard let type = HKQuantityType.quantityType(forIdentifier: identifier) else { return }
        
        // Create a predicate for "today only"
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        // Sum up all samples for today
        let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, error in
            DispatchQueue.main.async {
                let value = result?.sumQuantity()?.doubleValue(for: unit) ?? 0
                completion(value)
            }
        }
        healthStore.execute(query)
    }
    
    // MARK: - Fetch Weekly Steps (for Trends chart)
    func fetchWeeklySteps() {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        
        // Go back 7 days from today
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -6, to: endDate)!
        
        // Create daily intervals
        var interval = DateComponents()
        interval.day = 1
        
        let anchorDate = calendar.startOfDay(for: startDate)
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        // This query gives us daily step totals
        let query = HKStatisticsCollectionQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum,
            anchorDate: anchorDate,
            intervalComponents: interval
        )
        
        query.initialResultsHandler = { _, results, error in
            guard let results = results else { return }
            
            var dailyData: [DailyData] = []
            
            results.enumerateStatistics(from: startDate, to: endDate) { stats, _ in
                let steps = stats.sumQuantity()?.doubleValue(for: .count()) ?? 0
                let day = DailyData(date: stats.startDate, value: steps)
                dailyData.append(day)
            }
            
            DispatchQueue.main.async {
                self.weeklySteps = dailyData
            }
        }
        
        healthStore.execute(query)
    }
}

// MARK: - Data Models

// Represents a single day's data point (used for charts)
struct DailyData: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
    
    // Shorthand for displaying just the weekday (e.g. "Mon")
    var dayLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}
