//
//  AppState.swift
//  FinalFit
import Foundation
import Combine

class AppState: ObservableObject {
    @Published var healthKitAuthorized: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // User preferences
    @Published var dailyStepGoal: Int = 10000
    @Published var heartRateNotificationsEnabled: Bool = true
    @Published var distanceUnit: DistanceUnit = .kilometers
    
    func setError(_ message: String) {
        errorMessage = message
        // Auto-clear error after 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if self.errorMessage == message {
                self.errorMessage = nil
            }
        }
    }
}

enum DistanceUnit: String, CaseIterable {
    case kilometers = "km"
    case miles = "mi"
    
    var conversionFactor: Double {
        switch self {
        case .kilometers: return 1.0
        case .miles: return 0.621371
        }
    }
}
