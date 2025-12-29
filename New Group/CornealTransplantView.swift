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
    
    // Cache for regraft status
    private var _isRegraftPoint: Bool?
    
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
        let previousMeasurement = allMeasurements
            .filter { $0.eye == self.eye && $0.date < self.date }
            .max(by: { $0.date < $1.date })
        
        // If there's a previous measurement and it's a regraft, this is part of a new series
        return previousMeasurement?.isRegraft ?? false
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
    @StateObject private var viewModel = CornealTransplantViewModel()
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
        .navigationTitle("Corneal Transplant")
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
                CornealTransplantDataEntryView(viewModel: viewModel, selectedEye: selectedEye)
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
    let measurement: TransplantMeasurement
    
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
                SharedMeasurementValueView(
                    label: "Astigmatism",
                    value: String(format: "%.1f", measurement.astigmatism),
                    unit: "D"
                )
                
                Spacer()
                
                if measurement.hasRejection {
                    Label("Rejection", systemImage: "exclamationmark.triangle.fill")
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
}

#Preview {
    NavigationStack {
        CornealTransplantView()
    }
}

// Update MeasurementHistoryRow to make it tappable
struct MeasurementHistoryRow: View {
    let measurement: TransplantMeasurement
    @State private var isExpanded = false
    
    var body: some View {
        Button(action: {
            withAnimation {
                isExpanded.toggle()
            }
        }) {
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
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.right")
                        .foregroundColor(.gray)
                        .font(.caption)
                }
                
                if isExpanded {
                    VStack(spacing: 16) {
                        SharedMeasurementValueView(
                            label: "Pachymetry",
                            value: "\(measurement.pachymetry)",
                            unit: "μm"
                        )
                        SharedMeasurementValueView(
                            label: "Endothelial Count",
                            value: "\(measurement.ecd)",
                            unit: "cells/mm²"
                        )
                        SharedMeasurementValueView(
                            label: "IOP",
                            value: "\(measurement.iop)",
                            unit: "mmHg"
                        )
                    }
                    
                    Text("Steroid Regimen: \(measurement.steroidRegimen)")
                        .font(.caption)
                        .foregroundColor(.gray)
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
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// Helper view for displaying steroid regimen history
struct SteroidRegimenHistoryRow: View {
    let measurement: TransplantMeasurement
    
    var body: some View {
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

// Update TransplantHistoryView to use the new components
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
                    // ECD Graph
                    ECDGraphView(measurements: sortedMeasurements)
                    
                    // Pachymetry Graph
                    PachymetryGraphView(measurements: sortedMeasurements)
                    
                    // IOP Graph
                    IOPGraphView(measurements: sortedMeasurements)
                    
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
                            SteroidRegimenHistoryRow(measurement: latestMeasurement)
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
                                SteroidRegimenHistoryRow(measurement: measurement)
                            }
                        }
                        .transition(.opacity)
                        .animation(.easeInOut, value: showingSteroidHistory)
                    }
                    
                    // History Table
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Measurement History")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.top, 8)
                        
                        ForEach(sortedMeasurements.reversed()) { measurement in
                            MeasurementHistoryRow(measurement: measurement)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGray6))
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

// Add the missing graph views
struct ECDGraphView: View {
    let measurements: [TransplantMeasurement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Endothelial Cell Density")
                .font(.headline)
                .padding(.horizontal)
            
            // Placeholder for actual graph implementation
            Rectangle()
                .fill(Color.blue.opacity(0.1))
                .frame(height: 200)
                .overlay(
                    Text("ECD Graph")
                        .foregroundColor(.gray)
                )
                .cornerRadius(8)
                .padding(.horizontal)
        }
    }
}

struct PachymetryGraphView: View {
    let measurements: [TransplantMeasurement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pachymetry")
                .font(.headline)
                .padding(.horizontal)
            
            // Placeholder for actual graph implementation
            Rectangle()
                .fill(Color.blue.opacity(0.1))
                .frame(height: 200)
                .overlay(
                    Text("Pachymetry Graph")
                        .foregroundColor(.gray)
                )
                .cornerRadius(8)
                .padding(.horizontal)
        }
    }
}

struct IOPGraphView: View {
    let measurements: [TransplantMeasurement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Intraocular Pressure")
                .font(.headline)
                .padding(.horizontal)
            
            // Placeholder for actual graph implementation
            Rectangle()
                .fill(Color.blue.opacity(0.1))
                .frame(height: 200)
                .overlay(
                    Text("IOP Graph")
                        .foregroundColor(.gray)
                )
                .cornerRadius(8)
                .padding(.horizontal)
        }
    }
}
