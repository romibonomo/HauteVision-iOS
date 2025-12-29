import SwiftUI
import FirebaseAuth

struct KeratoconusDataEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: KeratoconusViewModel
    
    let selectedEye: EyeType
    @State private var eyeSelection: EyeType
    
    @State private var date = Date()
    @State private var k2 = ""
    @State private var kMax = ""
    @State private var thinnestPachymetry = ""
    @State private var thickestEpithelialSpot = ""
    @State private var thinnestEpithelialSpot = ""
    @State private var keratoconusRiskScore = 0
    @State private var documentedCylindricalIncrease = false
    @State private var subjectiveVisionLoss = false
    @State private var hasCrossLinking = false
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isSaving = false
    
    init(viewModel: KeratoconusViewModel, selectedEye: EyeType) {
        self.viewModel = viewModel
        self.selectedEye = selectedEye
        _eyeSelection = State(initialValue: selectedEye)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Basic Information")) {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    
                    Picker("Eye", selection: $eyeSelection) {
                        ForEach(EyeType.allCases) { eye in
                            Text(eye.rawValue).tag(eye)
                        }
                    }
                    .disabled(true) // Disabled because it's set from the parent view
                }
                
                Section(header: Text("Keratometry Measurements")) {
                    HStack {
                        Text("K2")
                        Spacer()
                        TextField("e.g., 49.0", text: $k2)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("D")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("K Max")
                        Spacer()
                        TextField("e.g., 52.5", text: $kMax)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("D")
                            .foregroundColor(.gray)
                    }
                }
                
                Section(header: Text("Pachymetry Measurements")) {
                    HStack {
                        Text("Thinnest Pachymetry")
                        Spacer()
                        TextField("e.g., 340", text: $thinnestPachymetry)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        Text("μm")
                            .foregroundColor(.gray)
                    }
                }
                
                Section(header: Text("Epithelial Measurements")) {
                    HStack {
                        Text("Thickest Epithelial Spot")
                        Spacer()
                        TextField("e.g., 58.25", text: $thickestEpithelialSpot)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("μm")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Thinnest Epithelial Spot")
                        Spacer()
                        TextField("e.g., 38", text: $thinnestEpithelialSpot)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        Text("μm")
                            .foregroundColor(.gray)
                    }
                }
                
                Section(header: Text("Risk Assessment")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Keratoconus Risk Score (0-10)")
                            .font(.subheadline)
                        
                        Text("Low Risk: 0-3, High Risk: ≥4")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Slider(value: Binding(
                            get: { Double(keratoconusRiskScore) },
                            set: { keratoconusRiskScore = Int($0) }
                        ), in: 0...10, step: 1)
                        
                        HStack {
                            Spacer()
                            Text("\(keratoconusRiskScore)")
                                .font(.headline)
                                .foregroundColor(keratoconusRiskScore >= 4 ? .red : .green)
                            Spacer()
                        }
                    }
                    
                    Toggle("Documented Cylindrical Increase ≥1D in a Year", isOn: $documentedCylindricalIncrease)
                    
                    Toggle("Subjective Vision Loss", isOn: $subjectiveVisionLoss)
                }
                
                Section(header: Text("Treatment")) {
                    Toggle("Crosslinking (CXL) Performed", isOn: $hasCrossLinking)
                        .tint(.red)
                }
            }
            .navigationTitle("Add Measurement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        saveData()
                    } label: {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text("Save")
                        }
                    }
                    .disabled(!isFormValid || isSaving)
                }
            }
            .alert(alertMessage, isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            }
        }
    }
    
    private var isFormValid: Bool {
        guard let k2Value = Double(k2),
              let kMaxValue = Double(kMax),
              let thinnestPachymetryValue = Int(thinnestPachymetry),
              let thickestEpithelialValue = Double(thickestEpithelialSpot),
              let thinnestEpithelialValue = Int(thinnestEpithelialSpot) else {
            return false
        }
        
        return k2Value > 0 && kMaxValue > 0 && thinnestPachymetryValue > 0 &&
               thickestEpithelialValue > 0 && thinnestEpithelialValue > 0
    }
    
    private func saveData() {
        guard isFormValid else {
            alertMessage = "Please fill in all required fields with valid values."
            showingAlert = true
            return
        }
        
        isSaving = true
        
        // Create the measurement object
        let measurement = KeratoconusMeasurement(
            userId: Auth.auth().currentUser?.uid ?? "",
            date: date,
            eye: selectedEye,
            k2: Double(k2) ?? 0,
            kMax: Double(kMax) ?? 0,
            thinnestPachymetry: Int(thinnestPachymetry) ?? 0,
            thickestEpithelialSpot: Double(thickestEpithelialSpot) ?? 0,
            thinnestEpithelialSpot: Int(thinnestEpithelialSpot) ?? 0,
            keratoconusRiskScore: keratoconusRiskScore,
            documentedCylindricalIncrease: documentedCylindricalIncrease,
            subjectiveVisionLoss: subjectiveVisionLoss,
            hasCrossLinking: hasCrossLinking
        )
        
        // Save the measurement
        Task {
            do {
                try await viewModel.addMeasurement(measurement)
                await MainActor.run {
                    isSaving = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isSaving = false
                    alertMessage = "Failed to save measurement: \(error.localizedDescription)"
                    showingAlert = true
                }
            }
        }
    }
}

struct KeratoconusDataEntryView_Previews: PreviewProvider {
    static var previews: some View {
        KeratoconusDataEntryView(viewModel: KeratoconusViewModel(), selectedEye: .OD)
    }
} 