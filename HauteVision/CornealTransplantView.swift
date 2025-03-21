import SwiftUI
import FirebaseFirestore

// Data model for a corneal transplant measurement
struct TransplantMeasurement: Identifiable, Codable {
    @DocumentID var id: String?
    var uuid: UUID
    let date: Date
    let eye: EyeType
    let ecd: Double
    let pachymetry: Double
    let iop: Double
    let steroidRegimen: String
    let isRegraft: Bool
    let transplantDate: Date
    
    // Formatted values for display
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    var formattedTransplantDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: transplantDate)
    }
    
    var formattedECD: String {
        return "\(Int(ecd)) cells/mm²"
    }
    
    var formattedPachymetry: String {
        return "\(Int(pachymetry)) µm"
    }
    
    var formattedIOP: String {
        return "\(Int(iop)) mmHg"
    }
    
    var timeElapsed: String {
        let components = Calendar.current.dateComponents([.month, .day], from: transplantDate, to: date)
        if let months = components.month, months >= 12 {
            let years = months / 12
            let remainingMonths = months % 12
            if remainingMonths == 0 {
                return "\(years) year\(years > 1 ? "s" : "")"
            } else {
                return "\(years) year\(years > 1 ? "s" : "") \(remainingMonths) month\(remainingMonths > 1 ? "s" : "")"
            }
        } else if let months = components.month, months > 0 {
            return "\(months) month\(months > 1 ? "s" : "")"
        } else if let days = components.day {
            return "\(days) day\(days > 1 ? "s" : "")"
        } else {
            return "Same day"
        }
    }
    
    // Custom initializer to generate a new UUID
    init(id: String? = nil, uuid: UUID = UUID(), date: Date, eye: EyeType, ecd: Double, pachymetry: Double, iop: Double, steroidRegimen: String, isRegraft: Bool, transplantDate: Date) {
        self.id = id
        self.uuid = uuid
        self.date = date
        self.eye = eye
        self.ecd = ecd
        self.pachymetry = pachymetry
        self.iop = iop
        self.steroidRegimen = steroidRegimen
        self.isRegraft = isRegraft
        self.transplantDate = transplantDate
    }
    
    // Helper function to determine if this is a regraft based on previous measurements
    func isRegraftPoint(allMeasurements: [TransplantMeasurement]) -> Bool {
        // If this measurement itself is marked as a regraft, return true
        if isRegraft {
            return true
        }
        
        // Otherwise, check if this is the first measurement after a regraft
        // by looking at the previous measurement for the same eye
        let previousMeasurements = allMeasurements
            .filter { $0.eye == self.eye && $0.date < self.date }
            .sorted(by: { $0.date > $1.date })
        
        // If there's a previous measurement and it's a regraft, this is part of a new series
        if let previousMeasurement = previousMeasurements.first, previousMeasurement.isRegraft {
            return true
        }
        
        return false
    }
    
    // Get color for this measurement based on regraft status
    func colorForMeasurement(allMeasurements: [TransplantMeasurement], defaultColor: Color = Color(.systemBlue)) -> Color {
        if isRegraft || isRegraftPoint(allMeasurements: allMeasurements) {
            return .red
        }
        return defaultColor
    }
    
    // Custom coding keys for Firestore
    enum CodingKeys: String, CodingKey {
        case id
        case uuid
        case date
        case eye
        case ecd
        case pachymetry
        case iop
        case steroidRegimen
        case isRegraft
        case transplantDate
    }
}

// Data manager for corneal transplant measurements
class TransplantDataManager {
    static let shared = TransplantDataManager()
    
    private let measurementsKey = "transplantMeasurements"
    
    func saveMeasurements(_ measurements: [TransplantMeasurement]) {
        do {
            let data = try JSONEncoder().encode(measurements)
            UserDefaults.standard.set(data, forKey: measurementsKey)
        } catch {
            print("Error saving transplant measurements: \(error)")
        }
    }
    
    func loadMeasurements() -> [TransplantMeasurement] {
        guard let data = UserDefaults.standard.data(forKey: measurementsKey) else {
            return []
        }
        
        do {
            return try JSONDecoder().decode([TransplantMeasurement].self, from: data)
        } catch {
            print("Error loading transplant measurements: \(error)")
            return []
        }
    }
}

// Main view for corneal transplant tracking
struct CornealTransplantView: View {
    @State private var measurements: [TransplantMeasurement] = []
    @State private var selectedEye: EyeType = .OD
    @State private var showingAddDataSheet = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Main content
            VStack(spacing: 16) {
                // Eye selector
                Picker("Select Eye", selection: $selectedEye) {
                    ForEach(EyeType.allCases) { eye in
                        Text(eye.rawValue).tag(eye)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                if !measurementsForSelectedEye.isEmpty {
                    // Show transplant history with graphs
                    TransplantHistoryView(measurements: measurementsForSelectedEye, selectedEye: selectedEye)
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
                        
                        Text("No \(selectedEye.shortName) Transplant Data")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(.darkText))
                        
                        Text("Add your first corneal transplant checkup data to start tracking your endothelial cell density, pachymetry, and intraocular pressure.")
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
            if !measurementsForSelectedEye.isEmpty {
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
            TransplantDataEntryView(selectedEye: selectedEye, onSave: { date, eye, ecd, pachymetry, iop, steroidRegimen, isRegraft, transplantDate in
                // Add the new measurement to our array
                let newMeasurement = TransplantMeasurement(
                    date: date,
                    eye: eye,
                    ecd: ecd,
                    pachymetry: pachymetry,
                    iop: iop,
                    steroidRegimen: steroidRegimen,
                    isRegraft: isRegraft,
                    transplantDate: transplantDate
                )
                measurements.append(newMeasurement)
                
                // Sort measurements by date for consistent display
                measurements.sort(by: { $0.date < $1.date })
                
                // Save the updated measurements
                TransplantDataManager.shared.saveMeasurements(measurements)
            })
        }
        .onAppear {
            // Load saved measurements when the view appears
            measurements = TransplantDataManager.shared.loadMeasurements()
            
            // Ensure measurements are sorted by date
            measurements.sort(by: { $0.date < $1.date })
        }
    }
    
    // Helper computed property to get measurements for the selected eye
    private var measurementsForSelectedEye: [TransplantMeasurement] {
        return measurements.filter { $0.eye == selectedEye }
    }
}

// View for displaying transplant history and graphs
struct TransplantHistoryView: View {
    let measurements: [TransplantMeasurement]
    let selectedEye: EyeType
    @State private var showingSteroidHistory = false
    
    // Filter measurements for the selected eye
    private var eyeMeasurements: [TransplantMeasurement] {
        measurements.filter { $0.eye == selectedEye }
    }
    
    // Sort measurements by date for consistent graph display
    private var sortedMeasurements: [TransplantMeasurement] {
        eyeMeasurements.sorted(by: { $0.date < $1.date })
    }
    
    // Get the most recent steroid regimen
    private var currentSteroidRegimen: String {
        sortedMeasurements.last?.steroidRegimen ?? "No regimen recorded"
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if sortedMeasurements.isEmpty {
                    PlaceholderDetailView(title: "Corneal Transplant")
                } else {
                    // ECD Graph with regraft support
                    DataGraphView(
                        data: sortedMeasurements.map { 
                            ($0.date, $0.ecd, $0.isRegraftPoint(allMeasurements: sortedMeasurements)) 
                        },
                        color: Color(.systemBlue),
                        title: "Endothelial Cell Density (cells/mm²)",
                        valueLabel: { value in "\(Int(value))" },
                        yAxisRange: 500...3500,
                        yAxisStepSize: 500,
                        normalRange: 2000...3000,
                        recommendedInterval: "First 3 months, 6 months, 12 months, then yearly"
                    )
                    
                    // Pachymetry Graph with regraft support
                    DataGraphView(
                        data: sortedMeasurements.map { 
                            ($0.date, $0.pachymetry, $0.isRegraftPoint(allMeasurements: sortedMeasurements)) 
                        },
                        color: Color(.systemBlue),
                        title: "Corneal Thickness (µm)",
                        valueLabel: { value in "\(Int(value))" },
                        yAxisRange: 400...650,
                        yAxisStepSize: 50,
                        normalRange: 500...550,
                        recommendedInterval: "First 3 months, 6 months, 12 months, then yearly"
                    )
                    
                    // IOP Graph with regraft support
                    DataGraphView(
                        data: sortedMeasurements.map { 
                            ($0.date, $0.iop, $0.isRegraftPoint(allMeasurements: sortedMeasurements)) 
                        },
                        color: Color(.systemBlue),
                        title: "Intraocular Pressure (mmHg)",
                        valueLabel: { value in "\(Int(value))" },
                        yAxisRange: 5...30,
                        yAxisStepSize: 5,
                        normalRange: 10...21,
                        recommendedInterval: "Every 4-6 months"
                    )
                    
                    // Current Steroid Regimen Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Current Steroid Regimen")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button(action: {
                                showingSteroidHistory.toggle()
                            }) {
                                HStack {
                                    Text("History")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                    
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.caption)
                                }
                                .foregroundColor(.blue)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        Text("Frequency and type of drops may change over time")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                        
                        // Display current steroid regimen
                        if let latestMeasurement = sortedMeasurements.last {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(latestMeasurement.formattedDate)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    
                                    Text(latestMeasurement.steroidRegimen)
                                        .font(.body)
                                        .foregroundColor(Color(.darkText))
                                }
                                
                                Spacer()
                                
                                if latestMeasurement.isRegraft {
                                    Text("Regraft")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.red)
                                        .cornerRadius(4)
                                }
                            }
                            .padding()
                            .background(latestMeasurement.isRegraft ? Color.red.opacity(0.05) : Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(latestMeasurement.isRegraft ? Color.red.opacity(0.3) : Color.blue.opacity(0.1), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                            .padding(.horizontal)
                        }
                    }
                    
                    // Steroid Regimen History (shown when history button is tapped)
                    if showingSteroidHistory {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Steroid Regimen History")
                                .font(.headline)
                                .padding(.horizontal)
                                .padding(.top, 8)
                            
                            // Display steroid regimen history
                            ForEach(sortedMeasurements.reversed().dropFirst(), id: \.id) { measurement in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(measurement.formattedDate)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        
                                        Text(measurement.steroidRegimen)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    if measurement.isRegraft {
                                        Text("Regraft")
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.red)
                                            .cornerRadius(4)
                                    }
                                }
                                .padding()
                                .background(measurement.isRegraft ? Color.red.opacity(0.05) : Color.white)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(measurement.isRegraft ? Color.red.opacity(0.3) : Color.clear, lineWidth: 1)
                                )
                                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                                .padding(.horizontal)
                            }
                        }
                        .transition(.opacity)
                        .animation(.easeInOut, value: showingSteroidHistory)
                    }
                    
                    // History Table - keep this sorted newest first for the table
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Measurement History")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.top, 8)
                        
                        ForEach(sortedMeasurements.reversed()) { measurement in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(formatDate(measurement.date))
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    
                                    Spacer()
                                    
                                    if measurement.isRegraft {
                                        Text("Regraft")
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.red)
                                            .cornerRadius(4)
                                    }
                                    
                                    Text(measurement.timeElapsed)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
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
                                        label: "IOP",
                                        value: "\(Int(measurement.iop))",
                                        unit: "mmHg"
                                    )
                                }
                                
                                Text("Steroid Regimen: \(measurement.steroidRegimen)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(measurement.isRegraft ? Color.red.opacity(0.05) : Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(measurement.isRegraft ? Color.red.opacity(0.3) : Color.clear, lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGray6))
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// View for entering new transplant data
struct TransplantDataEntryView: View {
    @Environment(\.dismiss) private var dismiss
    let selectedEye: EyeType
    @State private var checkupDate = Date()
    @State private var transplantDate = Date()
    @State private var cellDensity = ""
    @State private var pachymetry = ""
    @State private var iop = ""
    @State private var steroidRegimen = ""
    @State private var isRegraft = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showingMonitoringInfo = false
    
    var onSave: (Date, EyeType, Double, Double, Double, String, Bool, Date) -> Void
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Monitoring Guidelines Info
                    VStack(alignment: .leading, spacing: 8) {
                        Button(action: {
                            showingMonitoringInfo.toggle()
                        }) {
                            HStack {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.blue)
                                
                                Text("Monitoring Guidelines")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.blue)
                                
                                Spacer()
                                
                                Image(systemName: showingMonitoringInfo ? "chevron.up" : "chevron.down")
                                    .foregroundColor(.gray)
                                    .font(.caption)
                            }
                        }
                        
                        if showingMonitoringInfo {
                            VStack(alignment: .leading, spacing: 12) {
                                MonitoringGuidelineRow(
                                    title: "Specular Microscopy (ECD)",
                                    schedule: "First 3 months, 6 months, 12 months, then yearly"
                                )
                                
                                MonitoringGuidelineRow(
                                    title: "Pachymetry",
                                    schedule: "First 3 months, 6 months, 12 months, then yearly"
                                )
                                
                                MonitoringGuidelineRow(
                                    title: "IOP",
                                    schedule: "Every 4-6 months"
                                )
                                
                                MonitoringGuidelineRow(
                                    title: "Steroid Regimen",
                                    schedule: "May change in frequency or type of drop"
                                )
                                
                                if isRegraft {
                                    Text("Regraft measurements will be highlighted in red on your charts")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .padding(.top, 4)
                                }
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.horizontal)
                    
                    // Transplant Date Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("TRANSPLANT DATE")
                            .foregroundColor(Color(.darkGray))
                            .fontWeight(.semibold)
                            .font(.footnote)
                        
                        DatePicker("Transplant Date", selection: $transplantDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                        
                        Toggle(isOn: $isRegraft) {
                            HStack {
                                Text("This is a re-graft")
                                    .font(.subheadline)
                                    .foregroundColor(Color(.darkGray))
                                
                                if isRegraft {
                                    Text("(Will be highlighted in red)")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        
                        Divider()
                    }
                    .padding(.horizontal)
                    
                    // Checkup Date Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("CHECKUP DATE")
                            .foregroundColor(Color(.darkGray))
                            .fontWeight(.semibold)
                            .font(.footnote)
                        
                        DatePicker("Checkup Date", selection: $checkupDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                        
                        Text("Follow-up interval: \(followUpInterval)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Divider()
                    }
                    .padding(.horizontal)
                    
                    // Measurements Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("MEASUREMENTS FOR \(selectedEye.shortName)")
                            .foregroundColor(Color(.darkGray))
                            .fontWeight(.semibold)
                            .font(.footnote)
                        
                        // Cell Density Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Endothelial Cell Density (ECD)")
                                .foregroundColor(Color(.darkGray))
                                .font(.subheadline)
                            
                            TextField("cells/mm² (100-4000)", text: $cellDensity)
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
                        
                        // IOP Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Intraocular Pressure (IOP)")
                                .foregroundColor(Color(.darkGray))
                                .font(.subheadline)
                            
                            TextField("mmHg (2-50)", text: $iop)
                                .keyboardType(.numberPad)
                                .font(.system(size: 14))
                            
                            Text("Normal range: 10-21 mmHg")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                        }
                        
                        // Steroid Regimen Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Steroid Regimen")
                                .foregroundColor(Color(.darkGray))
                                .font(.subheadline)
                            
                            TextField("e.g., Pred Forte QID", text: $steroidRegimen)
                                .font(.system(size: 14))
                            
                            Text("Enter your current steroid medication and frequency")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Divider()
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
                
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
            .navigationTitle("Add \(selectedEye.shortName) Transplant Data")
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
    
    // Calculate follow-up interval based on transplant date and checkup date
    private var followUpInterval: String {
        let components = Calendar.current.dateComponents([.month, .day], from: transplantDate, to: checkupDate)
        if let months = components.month, months >= 12 {
            let years = months / 12
            let remainingMonths = months % 12
            if remainingMonths == 0 {
                return "\(years) year\(years > 1 ? "s" : "")"
            } else {
                return "\(years) year\(years > 1 ? "s" : "") \(remainingMonths) month\(remainingMonths > 1 ? "s" : "")"
            }
        } else if let months = components.month, months > 0 {
            return "\(months) month\(months > 1 ? "s" : "")"
        } else if let days = components.day {
            return "\(days) day\(days > 1 ? "s" : "")"
        } else {
            return "Same day"
        }
    }
    
    private func saveData() {
        // Validate inputs
        guard let ecdValue = Double(cellDensity), ecdValue >= 100, ecdValue <= 4000 else {
            alertMessage = "Please enter a valid ECD value between 100 and 4000 cells/mm²."
            showAlert = true
            return
        }
        
        guard let pachyValue = Double(pachymetry), pachyValue >= 300, pachyValue <= 700 else {
            alertMessage = "Please enter a valid pachymetry value between 300 and 700 µm."
            showAlert = true
            return
        }
        
        guard let iopValue = Double(iop), iopValue >= 2, iopValue <= 50 else {
            alertMessage = "Please enter a valid IOP value between 2 and 50 mmHg."
            showAlert = true
            return
        }
        
        guard !steroidRegimen.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertMessage = "Please enter your current steroid regimen."
            showAlert = true
            return
        }
        
        // Call the onSave closure with the validated data
        onSave(checkupDate, selectedEye, ecdValue, pachyValue, iopValue, steroidRegimen, isRegraft, transplantDate)
        dismiss()
    }
}

// Helper view for displaying monitoring guidelines
struct MonitoringGuidelineRow: View {
    let title: String
    let schedule: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            HStack(spacing: 4) {
                Image(systemName: "calendar.badge.clock")
                    .font(.caption)
                    .foregroundColor(.blue)
                
                Text(schedule)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}
