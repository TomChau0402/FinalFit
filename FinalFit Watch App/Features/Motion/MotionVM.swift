//
//  MotionVM.swift
//  FinalFit

import Foundation
import Combine

class MotionVM: ObservableObject {
    private let pedometerService: PedometerService
    private var cancellables = Set<AnyCancellable>()
    
    @Published var stepsToday: Int = 0
    @Published var distance: Double = 0
    @Published var caloriesBurned: Double = 0
    @Published var weeklySteps: [DailySteps] = []
    @Published var isLoading: Bool = false
    @Published var error: String?
    
    init(pedometerService: PedometerService) {
        self.pedometerService = pedometerService
        setupSubscriptions()
        fetchWeeklyData()
    }
    
    private func setupSubscriptions() {
        pedometerService.$stepsToday
            .receive(on: RunLoop.main)
            .sink { [weak self] steps in
                self?.stepsToday = steps
                self?.calculateCalories(steps: steps)
            }
            .store(in: &cancellables)
        
        pedometerService.$distance
            .receive(on: RunLoop.main)
            .sink { [weak self] distance in
                self?.distance = distance
            }
            .store(in: &cancellables)
    }
    
    private func calculateCalories(steps: Int) {
        // Rough estimate: 0.04 calories per step
        caloriesBurned = Double(steps) * 0.04
    }
    
    func fetchWeeklyData() {
        isLoading = true
        
        Task {
            var weeklyData: [DailySteps] = []
            let calendar = Calendar.current
            let today = Date()
            
            for dayOffset in 0..<7 {
                guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
                let startOfDay = calendar.startOfDay(for: date)
                let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
                
                do {
                    let data = try await pedometerService.fetchHistoricalData(from: startOfDay, to: endOfDay)
                    let dailySteps = DailySteps(
                        date: startOfDay,
                        steps: data.steps,
                        distance: data.distance
                    )
                    weeklyData.append(dailySteps)
                } catch {
                    await MainActor.run {
                        self.error = "Failed to fetch historical data"
                    }
                }
            }
            
            await MainActor.run {
                self.weeklySteps = weeklyData.reversed()
                self.isLoading = false
            }
        }
    }
    
    var weeklyTotalSteps: Int {
        weeklySteps.reduce(0) { $0 + $1.steps }
    }
    
    var dailyGoal: Int { 10000 } // 10,000 steps goal
    var goalProgress: Double {
        Double(stepsToday) / Double(dailyGoal)
    }
}

struct DailySteps: Identifiable {
    let id = UUID()
    let date: Date
    let steps: Int
    let distance: Double
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}
