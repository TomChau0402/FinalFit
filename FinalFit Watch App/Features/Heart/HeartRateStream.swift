//
//  HeartRateStream.swift
//  FinalFit
import HealthKit
import Combine

class HeartRateStream: ObservableObject {
    private let healthKitService: HealthKitService
    private var cancellables = Set<AnyCancellable>()
    
    @Published var currentHeartRate: Double = 0
    @Published var heartRateSamples: [HeartRateSample] = []
    @Published var averageHeartRate: Double = 0
    @Published var isLoading: Bool = false
    @Published var error: String?
    
    init(healthKitService: HealthKitService) {
        self.healthKitService = healthKitService
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        // Subscribe to HealthKit service updates
        healthKitService.$authorizationStatus
            .sink { [weak self] status in
                if status == .sharingAuthorized {
                    self?.fetchHeartRateData()
                }
            }
            .store(in: &cancellables)
    }
    
    func fetchHeartRateData() {
        isLoading = true
        error = nil
        
        Task {
            do {
                let endDate = Date()
                let startDate = Calendar.current.date(byAdding: .hour, value: -24, to: endDate)!
                
                let samples = try await healthKitService.fetchHeartRateSamples(
                    startDate: startDate,
                    endDate: endDate
                )
                
                await MainActor.run {
                    self.heartRateSamples = samples
                    self.currentHeartRate = samples.first?.value ?? 0
                    self.averageHeartRate = calculateAverageHeartRate(samples)
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    private func calculateAverageHeartRate(_ samples: [HeartRateSample]) -> Double {
        guard !samples.isEmpty else { return 0 }
        let total = samples.reduce(0) { $0 + $1.value }
        return total / Double(samples.count)
    }
    
    func getHeartRateZones() -> [String: Double] {
        let maxHeartRate = 220 - 30 // Rough estimate: 220 - age
        let current = currentHeartRate
        
        var zones: [String: Double] = [:]
        zones["Resting"] = current < 60 ? current : 0
        zones["Moderate"] = current >= 60 && current < Double(maxHeartRate) * 0.7 ? current : 0
        zones["Intense"] = current >= Double(maxHeartRate) * 0.7 ? current : 0
        
        return zones
    }
}
