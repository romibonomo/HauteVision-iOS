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

// Update the FuchsDystrophyView to display the "Add Data" button properly
struct FuchsDystrophyView: View {
    @State private var measurements: [FuchsMeasurement] = []
    @State private var showingAddDataSheet = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Main content
            VStack {
                if !measurements.isEmpty {
                    // Show Fuchs' dystrophy history with graphs
                    FuchsHistoryView(measurements: measurements)
                } else {
                    // Show empty state
                    VStack(spacing: 24) {
                        Spacer()
                        
                        Image("Cornea_icon")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80)
                            .foregroundColor(.blue)
                            .padding(.bottom, 8)
                        
                        Text("No Fuchs' Dystrophy Data")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(.darkText))
                        
                        Text("Add your first Fuchs' dystrophy checkup data to start tracking your endothelial cell density, pachymetry, and questionnaire scores.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color(.darkGray))
                            .padding(.horizontal, 40)
                        
                        Button {
                            showingAddDataSheet = true
                        } label: {
                            HStack {
                                Text("ADD DATA")
                                    .fontWeight(.semibold)
                                Image(systemName: "plus")
                            }
                            .foregroundColor(.white)
                            .frame(width: UIScreen.main.bounds.width - 80)
                            .frame(height: 48)
                        }
                        .background(Color(.systemBlue))
                        .cornerRadius(10)
                        .padding(.top, 16)
                        
                        Spacer()
                    }
                }
            }
            
            // Floating action button (only shown when there are measurements)
            if !measurements.isEmpty {
                Button {
                    showingAddDataSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color(.systemBlue))
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showingAddDataSheet) {
            FuchsDataEntryView(onSave: { date, ecd, pachymetry, score in
                // Add the new measurement to our array
                let newMeasurement = FuchsMeasurement(
                    date: date,
                    ecd: ecd,
                    pachymetry: pachymetry,
                    score: score
                )
                measurements.append(newMeasurement)
                
                // Sort measurements by date for consistent display
                measurements.sort(by: { $0.date < $1.date })
                
                // Save the updated measurements
                FuchsDataManager.shared.saveMeasurements(measurements)
            })
        }
        .onAppear {
            // Load saved measurements when the view appears
            measurements = FuchsDataManager.shared.loadMeasurements()
            
            // Ensure measurements are sorted by date
            measurements.sort(by: { $0.date < $1.date })
        }
    }
}

// Update the FuchsHistoryView to sort measurements by date for proper graph display
struct FuchsHistoryView: View {
    let measurements: [FuchsMeasurement]
    
    // Sort measurements by date for consistent graph display
    private var sortedMeasurements: [FuchsMeasurement] {
        measurements.sorted(by: { $0.date < $1.date })
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if measurements.isEmpty {
                    PlaceholderDetailView(title: "Fuchs' Dystrophy")
                } else {
                    // ECD Graph - now with automatic y-axis range
                    DataGraphView(
                        data: sortedMeasurements.map { ($0.date, $0.ecd) },
                        color: Color(.systemBlue),
                        title: "Endothelial Cell Density (cells/mm²)",
                        valueLabel: { value in "\(Int(value))" },
                        yAxisRange: 500...3500, // This is now just a fallback
                        yAxisStepSize: 500,
                        normalRange: 2000...3000
                    )
                    
                    // Pachymetry Graph - now with automatic y-axis range
                    DataGraphView(
                        data: sortedMeasurements.map { ($0.date, $0.pachymetry) },
                        color: Color(.systemBlue),
                        title: "Corneal Thickness (µm)",
                        valueLabel: { value in "\(Int(value))" },
                        yAxisRange: 400...650, // This is now just a fallback
                        yAxisStepSize: 50,
                        normalRange: 500...550
                    )
                    
                    // Symptom Score Graph - now with automatic y-axis range
                    DataGraphView(
                        data: sortedMeasurements.map { ($0.date, Double($0.score)) },
                        color: Color(.systemBlue),
                        title: "Fuchs Score",
                        valueLabel: { value in "\(Int(value))" },
                        yAxisRange: 0...10, // This is now just a fallback
                        yAxisStepSize: 1,
                        normalRange: 0...3
                    )
                    
                    // History Table - keep this sorted newest first for the table
                    VStack(alignment: .leading, spacing: 12) {
                        Text("History")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.top, 8)
                        
                        ForEach(measurements.sorted(by: { $0.date > $1.date })) { measurement in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(formatDate(measurement.date))
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .font(.caption)
                                }
                                
                                HStack(spacing: 16) {
                                    MeasurementValueView(
                                        label: "ECD",
                                        value: "\(Int(measurement.ecd))",
                                        unit: "cells/mm²"
                                    )
                                    
                                    MeasurementValueView(
                                        label: "Pachymetry",
                                        value: "\(Int(measurement.pachymetry))",
                                        unit: "µm"
                                    )
                                    
                                    MeasurementValueView(
                                        label: "Score",
                                        value: "\(measurement.score)",
                                        unit: "/10"
                                    )
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGray6))
        .navigationTitle("Fuchs' Dystrophy")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// Update the FuchsDataEntryView to return actual values
struct FuchsDataEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var checkupDate = Date()
    @State private var cellDensity = ""
    @State private var pachymetry = ""
    @State private var questionnaireScore = 0
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var onSave: (Date, Double, Double, Int) -> Void
    
    var body: some View {
        NavigationStack {
            VStack {
                VStack(spacing: 32) {
                    // Date Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("DATE")
                            .foregroundColor(Color(.darkGray))
                            .fontWeight(.semibold)
                            .font(.footnote)
                        
                        DatePicker("Checkup Date", selection: $checkupDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                        
                        Divider()
                    }
                    
                    // Measurements Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("MEASUREMENTS")
                            .foregroundColor(Color(.darkGray))
                            .fontWeight(.semibold)
                            .font(.footnote)
                        
                        // Cell Density Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Endothelial Cell Density (ECD)")
                                .foregroundColor(Color(.darkGray))
                                .font(.subheadline)
                            
                            TextField("cells/mm² (100-10000)", text: $cellDensity)
                                .keyboardType(.numberPad)
                                .font(.system(size: 14))
                            
                            Text("Normal range: 2000-3000 cells/mm²")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                        }
                        
                        // Pachymetry Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Corneal Thickness (Pachymetry)")
                                .foregroundColor(Color(.darkGray))
                                .font(.subheadline)
                            
                            TextField("µm (300-700)", text: $pachymetry)
                                .keyboardType(.numberPad)
                                .font(.system(size: 14))
                            
                            Text("Normal range: 500-550 µm")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                        }
                        
                        // Questionnaire Score Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Fuchs Questionnaire Score: \(questionnaireScore)")
                                .foregroundColor(Color(.darkGray))
                                .font(.subheadline)
                            
                            HStack {
                                Button {
                                    if questionnaireScore > 0 {
                                        questionnaireScore -= 1
                                    }
                                } label: {
                                    Image(systemName: "minus")
                                        .foregroundColor(.blue)
                                        .frame(width: 32, height: 32)
                                        .background(Color(.systemGray6))
                                        .clipShape(Circle())
                                }
                                
                                Spacer()
                                
                                Button {
                                    if questionnaireScore < 10 {
                                        questionnaireScore += 1
                                    }
                                } label: {
                                    Image(systemName: "plus")
                                        .foregroundColor(.blue)
                                        .frame(width: 32, height: 32)
                                        .background(Color(.systemGray6))
                                        .clipShape(Circle())
                                }
                            }
                            
                            Text("Higher scores indicate more severe symptoms")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                        }
                    }
                }
                .padding()
                
                Spacer()
                
                // Save Button
                Button {
                    saveData()
                } label: {
                    HStack {
                        Text("SAVE")
                            .fontWeight(.semibold)
                        Image(systemName: "arrow.right")
                    }
                    .foregroundColor(.white)
                    .frame(width: UIScreen.main.bounds.width - 32, height: 48)
                }
                .background(Color(.systemBlue))
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.bottom, 16)
            }
            .navigationTitle("Add Fuchs' Dystrophy Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .background(Color.white)
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Invalid Input"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
    
    private func saveData() {
        // Validate inputs
        guard let ecdValue = Double(cellDensity), ecdValue >= 100, ecdValue <= 10000 else {
            alertMessage = "Please enter a valid ECD value between 100 and 10000 cells/mm²."
            showAlert = true
            return
        }
        
        guard let pachyValue = Double(pachymetry), pachyValue >= 300, pachyValue <= 700 else {
            alertMessage = "Please enter a valid pachymetry value between 300 and 700 µm."
            showAlert = true
            return
        }
        
        // Call the onSave closure with the validated data
        onSave(checkupDate, ecdValue, pachyValue, questionnaireScore)
        dismiss()
    }
} 