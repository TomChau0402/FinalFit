//
//  StepDetailView.swift
//  FinalFit
import SwiftUI
import Charts
import Combine

struct StepsDetailView: View {
    @StateObject private var motionVM: MotionVM
    @EnvironmentObject var appState: AppState
    
    init() {
        let pedometerService = PedometerService()
        _motionVM = StateObject(wrappedValue: MotionVM(pedometerService: pedometerService))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    stepsOverview
                    goalProgressView
                    weeklyChart
                    statisticsView
                }
                .padding()
            }
            .navigationTitle("Activity")
            .refreshable {
                motionVM.fetchWeeklyData()
            }
        }
    }
    
    private var stepsOverview: some View {
        HStack(spacing: 20) {
            MetricCard(
                title: "Steps Today",
                value: "\(motionVM.stepsToday)",
                unit: "steps",
                icon: "figure.walk",
                color: .blue
            )
            
            MetricCard(
                title: "Distance",
                value: String(format: "%.2f", motionVM.distance / 1000),
                unit: "km",
                icon: "point.topleft.down.curvedto.point.bottomright.up",
                color: .green
            )
        }
    }
    
    private var goalProgressView: some View {
        VStack(alignment: .leading) {
            Text("Daily Goal")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(motionVM.stepsToday) / \(motionVM.dailyGoal)")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Spacer()
                    Text("\(Int(motionVM.goalProgress * 100))%")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                ProgressView(value: motionVM.goalProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
            }
            .padding()
            .background(Color(.gray))
            .cornerRadius(12)
            .shadow(radius: 2)
        }
    }
    
    private var weeklyChart: some View {
        VStack(alignment: .leading) {
            Text("Weekly Activity")
                .font(.headline)
            
            Chart(motionVM.weeklySteps) { daily in
                BarMark(
                    x: .value("Day", daily.dayName),
                    y: .value("Steps", daily.steps)
                )
                .foregroundStyle(.blue.gradient)
            }
            .frame(height: 200)
            .padding()
            .background(Color(.blue))
            .cornerRadius(12)
            .shadow(radius: 2)
        }
    }
    
    private var statisticsView: some View {
        VStack(alignment: .leading) {
            Text("Statistics")
                .font(.headline)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 10) {
                StatView(
                    title: "Weekly Total",
                    value: "\(motionVM.weeklyTotalSteps)",
                    unit: "steps"
                )
                
                StatView(
                    title: "Calories",
                    value: "\(Int(motionVM.caloriesBurned))",
                    unit: "cal"
                )
                
                StatView(
                    title: "Avg Daily",
                    value: "\(motionVM.weeklySteps.isEmpty ? 0 : motionVM.weeklyTotalSteps / motionVM.weeklySteps.count)",
                    unit: "steps"
                )
                
                StatView(
                    title: "Best Day",
                    value: "\(motionVM.weeklySteps.map(\.steps).max() ?? 0)",
                    unit: "steps"
                )
            }
        }
        .padding()
        .background(Color(.blue))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}
