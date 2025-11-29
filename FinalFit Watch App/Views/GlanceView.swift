//
//  GlanceView.swift
//  FinalFit
import SwiftUI
import Combine

struct GlanceView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var healthKitService = HealthKitService()
    @StateObject private var pedometerService = PedometerService()
    
    @State private var heartRateStream: HeartRateStream?
    @State private var motionVM: MotionVM?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if !appState.healthKitAuthorized {
                        authorizationView
                    } else {
                        overviewMetrics
                        quickStats
                    }
                }
                .padding()
            }
            .navigationTitle("FinalFit")
            .onAppear {
                setupServices()
            }
        }
    }
    
    private func setupServices() {
        if heartRateStream == nil {
            heartRateStream = HeartRateStream(healthKitService: healthKitService)
        }
        if motionVM == nil {
            motionVM = MotionVM(pedometerService: pedometerService)
        }
    }
    
    private var authorizationView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.text.square")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Welcome to FinalFit")
                .font(.title)
                .fontWeight(.bold)
            
            Text("To get started, please authorize HealthKit access to track your fitness data.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            Button("Authorize HealthKit") {
                Task {
                    do {
                        try await healthKitService.requestAuthorization()
                        await MainActor.run {
                            appState.healthKitAuthorized = true
                        }
                    } catch {
                        print("Authorization failed: \(error)")
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.gray))
        .cornerRadius(12)
    }
    
    private var overviewMetrics: some View {
        VStack(spacing: 15) {
            HStack(spacing: 15) {
                if let heartRateStream = heartRateStream {
                    MetricCard(
                        title: "Heart Rate",
                        value: "\(Int(heartRateStream.currentHeartRate))",
                        unit: "BPM",
                        icon: "heart.fill",
                        color: .red
                    )
                }
                
                if let motionVM = motionVM {
                    MetricCard(
                        title: "Steps",
                        value: "\(motionVM.stepsToday)",
                        unit: "today",
                        icon: "figure.walk",
                        color: .blue
                    )
                }
            }
            
            HStack(spacing: 15) {
                if let motionVM = motionVM {
                    MetricCard(
                        title: "Distance",
                        value: String(format: "%.1f", motionVM.distance / 1000),
                        unit: "km",
                        icon: "point.topleft.down.curvedto.point.bottomright.up",
                        color: .green
                    )
                    
                    MetricCard(
                        title: "Calories",
                        value: "\(Int(motionVM.caloriesBurned))",
                        unit: "burned",
                        icon: "flame.fill",
                        color: .orange
                    )
                }
            }
        }
    }
    
    private var quickStats: some View {
        VStack(alignment: .leading) {
            Text("Quick Stats")
                .font(.headline)
                .padding(.horizontal)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                if let heartRateStream = heartRateStream {
                    QuickStatCard(
                        title: "Avg Heart Rate",
                        value: "\(Int(heartRateStream.averageHeartRate))",
                        unit: "BPM",
                        color: .red
                    )
                }
                
                if let motionVM = motionVM {
                    QuickStatCard(
                        title: "Goal Progress",
                        value: "\(Int(motionVM.goalProgress * 100))",
                        unit: "%",
                        color: .blue
                    )
                    
                    QuickStatCard(
                        title: "Weekly Steps",
                        value: "\(motionVM.weeklyTotalSteps)",
                        unit: "steps",
                        color: .green
                    )
                    
                    QuickStatCard(
                        title: "Best Day",
                        value: "\(motionVM.weeklySteps.map(\.steps).max() ?? 0)",
                        unit: "steps",
                        color: .orange
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}

struct QuickStatCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(color)
                
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.blue))
        .cornerRadius(8)
        .shadow(radius: 1)
    }
}
