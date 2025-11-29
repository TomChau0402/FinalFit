//
//  HealthKitService.swift
//  FinalFit
import HealthKit
import Combine

class HealthKitService: ObservableObject {
    private let healthStore = HKHealthStore()
    
    @Published var isAvailable: Bool = false
    @Published var authorizationStatus: HKAuthorizationStatus = .notDetermined
    
    private let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    private let stepsType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    
    init() {
        checkAvailability()
        updateAuthorizationStatus()
    }
    
    private func checkAvailability() {
        isAvailable = HKHealthStore.isHealthDataAvailable()
    }
    
    func updateAuthorizationStatus() {
        let heartRateStatus = healthStore.authorizationStatus(for: heartRateType)
        let stepsStatus = healthStore.authorizationStatus(for: stepsType)
        
        // Consider authorized if both types are authorized
        authorizationStatus = (heartRateStatus == .sharingAuthorized && stepsStatus == .sharingAuthorized) ? .sharingAuthorized : .notDetermined
    }
    
    func requestAuthorization() async throws {
        guard isAvailable else {
            throw HealthKitError.notAvailable
        }
        
        let typesToShare: Set<HKSampleType> = []
        let typesToRead: Set<HKObjectType> = [heartRateType, stepsType]
        
        try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
        
        await MainActor.run {
            updateAuthorizationStatus()
        }
    }
    
    func fetchHeartRateSamples(startDate: Date, endDate: Date) async throws -> [HeartRateSample] {
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: heartRateType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let heartRateSamples = samples?.compactMap { sample -> HeartRateSample? in
                    guard let quantitySample = sample as? HKQuantitySample else { return nil }
                    let bpm = quantitySample.quantity.doubleValue(for: HKUnit(from: "count/min"))
                    return HeartRateSample(
                        id: sample.uuid,
                        value: bpm,
                        startDate: sample.startDate,
                        endDate: sample.endDate
                    )
                } ?? []
                
                continuation.resume(returning: heartRateSamples)
            }
            
            healthStore.execute(query)
        }
    }
    
    func fetchStepCount(startDate: Date, endDate: Date) async throws -> Double {
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepsType,
                quantitySamplePredicate: predicate
            ) { _, statistics, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let steps = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                continuation.resume(returning: steps)
            }
            
            healthStore.execute(query)
        }
    }
    
    func fetchCurrentHeartRate() async throws -> Double? {
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let predicate = HKQuery.predicateForSamples(withStart: Date().addingTimeInterval(-3600), end: Date(), options: .strictEndDate)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: heartRateType,
                predicate: predicate,
                limit: 1,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                
                let bpm = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
                continuation.resume(returning: bpm)
            }
            
            healthStore.execute(query)
        }
    }
}

enum HealthKitError: Error {
    case notAvailable
    case authorizationFailed
    case queryFailed
}

struct HeartRateSample: Identifiable {
    let id: UUID
    let value: Double
    let startDate: Date
    let endDate: Date
}

