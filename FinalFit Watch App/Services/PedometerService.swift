import CoreMotion
import Combine

class PedometerService: ObservableObject {
    private let pedometer = CMPedometer()
    
    @Published var stepsToday: Int = 0
    @Published var distance: Double = 0
    @Published var isAvailable: Bool = false
    @Published var error: Error?
    
    init() {
        checkAvailability()
        startLiveUpdates()
    }
    
    private func checkAvailability() {
        isAvailable = CMPedometer.isStepCountingAvailable() &&
                     CMPedometer.isDistanceAvailable()
    }
    
    func startLiveUpdates() {
        guard isAvailable else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        pedometer.startUpdates(from: startOfDay) { [weak self] data, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.error = error
                    return
                }
                
                if let data = data {
                    // FIXED: numberOfSteps is non-optional NSNumber, so we use .intValue directly
                    self?.stepsToday = data.numberOfSteps.intValue
                    
                    // distance is optional NSNumber, so we need optional chaining
                    self?.distance = data.distance?.doubleValue ?? 0
                }
            }
        }
    }
    
    func fetchHistoricalData(from startDate: Date, to endDate: Date) async throws -> PedometerData {
        return try await withCheckedThrowingContinuation { continuation in
            pedometer.queryPedometerData(from: startDate, to: endDate) { data, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                // FIXED: Proper handling of both optional and non-optional properties
                let steps = data?.numberOfSteps.intValue ?? 0
                let distance = data?.distance?.doubleValue ?? 0
                
                let pedometerData = PedometerData(
                    steps: steps,
                    distance: distance,
                    startDate: startDate,
                    endDate: endDate
                )
                
                continuation.resume(returning: pedometerData)
            }
        }
    }
    
    func stopUpdates() {
        pedometer.stopUpdates()
    }
    
    deinit {
        stopUpdates()
    }
}

struct PedometerData {
    let steps: Int
    let distance: Double
    let startDate: Date
    let endDate: Date
    
    var formattedSteps: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: steps)) ?? "\(steps)"
    }
    
    var formattedDistance: String {
        String(format: "%.2f km", distance / 1000) // Convert meters to kilometers
    }
}
