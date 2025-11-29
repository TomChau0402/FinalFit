//
//  PedometerService.swift
//  FinalFit
import SwiftUI
import Charts
import Combine

struct HeartDetailView: View {
    @StateObject private var heartRateStream: HeartRateStream
    @EnvironmentObject var appState: AppState
    
    init() {
        let healthKitService = HealthKitService()
        _heartRateStream = StateObject(wrappedValue: HeartRateStream(healthKitService: healthKitService))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if heartRateStream.isLoading {
                        ProgressView("Loading heart rate data...")
                    } else if let error = heartRateStream.error {
                        ErrorView(error: error, retryAction: {
                            heartRateStream.fetchHeartRateData()
                        })
                    } else {
                        currentHeartRateView
                        heartRateChart
                        heartRateZonesView
                        statisticsView
                    }
                }
                .padding()
            }
            .navigationTitle("Heart Rate")
            .refreshable {
                heartRateStream.fetchHeartRateData()
            }
            .onAppear {
                if appState.healthKitAuthorized {
                    heartRateStream.fetchHeartRateData()
                }
            }
        }
    }
    
    private var currentHeartRateView: some View {
        MetricCard(
            title: "Current Heart Rate",
            value: "\(Int(heartRateStream.currentHeartRate))",
            unit: "BPM",
            icon: "heart.fill",
            color: .red
        )
    }
    
    private var heartRateChart: some View {
        VStack(alignment: .leading) {
            Text("Last 24 Hours")
                .font(.headline)
                .padding(.horizontal)
            
            Chart(heartRateStream.heartRateSamples.prefix(100)) { sample in
                LineMark(
                    x: .value("Time", sample.startDate),
                    y: .value("BPM", sample.value)
                )
                .foregroundStyle(.red.gradient)
            }
            .frame(height: 200)
            .padding()
            .background(Color(.yellow))
            .cornerRadius(12)
            .shadow(radius: 2)
        }
    }
    
    private var heartRateZonesView: some View {
        VStack(alignment: .leading) {
            Text("Heart Rate Zones")
                .font(.headline)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
                ForEach(Array(heartRateStream.getHeartRateZones().keys.sorted()), id: \.self) { zone in
                    VStack {
                        Text(zone)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(heartRateStream.getHeartRateZones()[zone] ?? 0))")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("BPM")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.gray))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.blue))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var statisticsView: some View {
        HStack {
            StatView(
                title: "Average",
                value: "\(Int(heartRateStream.averageHeartRate))",
                unit: "BPM"
            )
            
            StatView(
                title: "Min",
                value: "\(Int(heartRateStream.heartRateSamples.map(\.value).min() ?? 0))",
                unit: "BPM"
            )
            
            StatView(
                title: "Max",
                value: "\(Int(heartRateStream.heartRateSamples.map(\.value).max() ?? 0))",
                unit: "BPM"
            )
        }
    }
}

struct StatView: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.red))
        .cornerRadius(8)
    }
}

struct ErrorView: View {
    let error: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            Text("Error")
                .font(.headline)
            Text(error)
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            Button("Retry", action: retryAction)
                .buttonStyle(.bordered)
        }
        .padding()
    }
}
