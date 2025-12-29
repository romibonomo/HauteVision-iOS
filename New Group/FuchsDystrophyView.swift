import SwiftUI

// Fix the FuchsMeasurement struct to properly handle Codable with UUID
struct FuchsMeasurement: Identifiable, Codable {
    var id: UUID
    let date: Date
    let ecd: Double
    let pachymetry: Double
    let score: Int
    
    // Formatted values for display
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    var formattedECD: String {
        return "\(Int(ecd)) cells/mm²"
    }
    
    var formattedPachymetry: String {
        return "\(Int(pachymetry)) µm"
    }
    
    var formattedScore: String {
        return "\(score)"
    }
    
    // Custom initializer to generate a new UUID
    init(id: UUID = UUID(), date: Date, ecd: Double, pachymetry: Double, score: Int) {
        self.id = id
        self.date = date
        self.ecd = ecd
        self.pachymetry = pachymetry
        self.score = score
    }
}

// Add a DataManager to handle persistence
class FuchsDataManager {
    static let shared = FuchsDataManager()
    
    private let measurementsKey = "fuchsMeasurements"
    
    func saveMeasurements(_ measurements: [FuchsMeasurement]) {
        do {
            let data = try JSONEncoder().encode(measurements)
            UserDefaults.standard.set(data, forKey: measurementsKey)
        } catch {
            print("Error saving Fuchs' measurements: \(error)")
        }
    }
    
    func loadMeasurements() -> [FuchsMeasurement] {
        guard let data = UserDefaults.standard.data(forKey: measurementsKey) else {
            return []
        }
        
        do {
            return try JSONDecoder().decode([FuchsMeasurement].self, from: data)
        } catch {
            print("Error loading Fuchs' measurements: \(error)")
            return []
        }
    }
}

// Add the ViewModel class
@MainActor
class FuchsViewModel: ObservableObject {
    @Published private(set) var measurements: [FuchsMeasurement] = []
    
    init() {
        Task {
            await fetchMeasurements()
        }
    }
    
    func fetchMeasurements() async {
        measurements = FuchsDataManager.shared.loadMeasurements()
        measurements.sort(by: { $0.date > $1.date })
    }
    
    func addMeasurement(date: Date, ecd: Double, pachymetry: Double, score: Int) {
        let newMeasurement = FuchsMeasurement(
            date: date,
            ecd: ecd,
            pachymetry: pachymetry,
            score: score
        )
        measurements.append(newMeasurement)
        measurements.sort(by: { $0.date > $1.date })
        FuchsDataManager.shared.saveMeasurements(measurements)
    }
}

// Update the FuchsDystrophyView to display the "Add Data" button properly
struct FuchsDystrophyView: View {
    @StateObject private var viewModel = FuchsViewModel()
    @State private var showingAddMeasurement = false
    @State private var selectedEye: EyeType = .OD
    
    var body: some View {
        VStack(spacing: 20) {
            // Eye Selection
            Picker("Eye", selection: $selectedEye) {
                ForEach(EyeType.allCases) { eye in
                    Text(eye.rawValue).tag(eye)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .padding()
            } else {
                // Measurement List
                List {
                    ForEach(viewModel.getMeasurements(for: selectedEye)) { measurement in
                        MeasurementRow(measurement: measurement)
                    }
                    .onDelete { indexSet in
                        Task {
                            let measurements = viewModel.getMeasurements(for: selectedEye)
                            for index in indexSet {
                                try? await viewModel.deleteMeasurement(measurements[index])
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .overlay {
                    if viewModel.getMeasurements(for: selectedEye).isEmpty {
                        ContentUnavailableView(
                            "No Measurements",
                            systemImage: "eye",
                            description: Text("Add your first measurement to track your progress")
                        )
                    }
                }
            }
        }
        .navigationTitle("Fuchs' Dystrophy")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddMeasurement = true
                } label: {
                    Label("Add Measurement", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddMeasurement) {
            NavigationStack {
                FuchsDystrophyDataEntryView(viewModel: viewModel, selectedEye: selectedEye)
            }
        }
        .task {
            await viewModel.fetchMeasurements()
        }
        .refreshable {
            await viewModel.fetchMeasurements()
        }
    }
}

struct MeasurementRow: View {
    let measurement: FuchsMeasurement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(formattedDate(measurement.date))
                .font(.headline)
            
            HStack {
                SharedMeasurementValueView(
                    label: "ECD",
                    value: String(format: "%.0f", measurement.ecd),
                    unit: "cells/mm²"
                )
                
                Spacer()
                
                SharedMeasurementValueView(
                    label: "Pachymetry",
                    value: "\(measurement.pachymetry)",
                    unit: "μm"
                )
            }
            
            HStack {
                Text("Severity Score: \(measurement.score)/4")
                    .font(.subheadline)
                    .foregroundColor(severityColor(score: measurement.score))
                
                Spacer()
                
                if measurement.hasGuttae {
                    Label("Guttae Present", systemImage: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                }
                
                if measurement.hasPainfulBullae {
                    Label("Painful Bullae", systemImage: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                }
            }
            
            if let notes = measurement.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func severityColor(score: Int) -> Color {
        switch score {
        case 0: return .green
        case 1: return .yellow
        case 2: return .orange
        case 3, 4: return .red
        default: return .gray
        }
    }
}

#Preview {
    NavigationStack {
        FuchsDystrophyView()
    }
} 