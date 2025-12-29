import SwiftUI
import Charts

struct KeratoconusView: View {
    @StateObject private var viewModel = KeratoconusViewModel()
    @State private var selectedEye: EyeType = .OD
    @State private var showingAddMeasurement = false
    @State private var showingDeleteConfirmation = false
    @State private var measurementToDelete: KeratoconusMeasurement?
    
    var body: some View {
        VStack(spacing: 0) {
            // Eye selector
            Picker("Eye", selection: $selectedEye) {
                ForEach(EyeType.allCases) { eye in
                    Text(eye.rawValue).tag(eye)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            
            // Content
            ScrollView {
                VStack(spacing: 20) {
                    // Add measurement button
                    Button {
                        showingAddMeasurement = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add New Measurement")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    
                    // Graphs section
                    if !viewModel.getMeasurements(for: selectedEye).isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Measurements Over Time")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            // K2 Graph
                            createGraphCard(
                                title: "K2 Values",
                                data: viewModel.getMeasurements(for: selectedEye).map { ($0.date, $0.k2, $0.hasCrossLinking) },
                                valueLabel: { String(format: "%.1f", $0) },
                                color: .blue,
                                normalRange: 41.0...46.0,
                                unit: "D"
                            )
                            
                            // K Max Graph
                            createGraphCard(
                                title: "K Max Values",
                                data: viewModel.getMeasurements(for: selectedEye).map { ($0.date, $0.kMax, $0.hasCrossLinking) },
                                valueLabel: { String(format: "%.1f", $0) },
                                color: .orange,
                                normalRange: 41.0...46.0,
                                unit: "D"
                            )
                            
                            // Thinnest Pachymetry Graph
                            createGraphCard(
                                title: "Thinnest Pachymetry",
                                data: viewModel.getMeasurements(for: selectedEye).map { ($0.date, Double($0.thinnestPachymetry), $0.hasCrossLinking) },
                                valueLabel: { String(format: "%.0f", $0) },
                                color: .green,
                                normalRange: 500.0...600.0,
                                unit: "μm"
                            )
                            
                            // Epithelial Thickness Graphs
                            createGraphCard(
                                title: "Epithelial Thickness",
                                data: viewModel.getMeasurements(for: selectedEye).map { ($0.date, $0.thickestEpithelialSpot, $0.hasCrossLinking) },
                                valueLabel: { String(format: "%.2f", $0) },
                                color: .purple,
                                normalRange: 50.0...60.0,
                                unit: "μm",
                                subtitle: "Thickest Spot"
                            )
                            
                            createGraphCard(
                                title: "Epithelial Thickness",
                                data: viewModel.getMeasurements(for: selectedEye).map { ($0.date, Double($0.thinnestEpithelialSpot), $0.hasCrossLinking) },
                                valueLabel: { String(format: "%.0f", $0) },
                                color: .indigo,
                                normalRange: 38.0...50.0,
                                unit: "μm",
                                subtitle: "Thinnest Spot"
                            )
                            
                            // Risk Score Graph
                            createGraphCard(
                                title: "Keratoconus Risk Score",
                                data: viewModel.getMeasurements(for: selectedEye).map { ($0.date, Double($0.keratoconusRiskScore), $0.hasCrossLinking) },
                                valueLabel: { String(format: "%.0f", $0) },
                                color: .red,
                                normalRange: 0.0...3.0,
                                unit: "",
                                subtitle: "Low Risk: 0-3, High Risk: ≥4"
                            )
                        }
                    }
                    
                    // Measurements list
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Measurement History")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding()
                        } else if viewModel.getMeasurements(for: selectedEye).isEmpty {
                            Text("No measurements recorded yet")
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding()
                        } else {
                            ForEach(viewModel.getMeasurements(for: selectedEye)) { measurement in
                                MeasurementRow(measurement: measurement)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        measurementToDelete = measurement
                                        showingDeleteConfirmation = true
                                    }
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle("Keratoconus")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddMeasurement) {
            KeratoconusDataEntryView(viewModel: viewModel, selectedEye: selectedEye)
        }
        .alert("Delete Measurement", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let measurement = measurementToDelete {
                    Task {
                        try? await viewModel.deleteMeasurement(measurement)
                    }
                }
            }
        } message: {
            Text("Are you sure you want to delete this measurement? This action cannot be undone.")
        }
        .task {
            await viewModel.fetchMeasurements()
        }
        .refreshable {
            await viewModel.fetchMeasurements()
        }
        .background(Color(.systemBackground))
    }
    
    // Helper function to create graph cards
    private func createGraphCard(
        title: String,
        data: [(Date, Double, Bool)],
        valueLabel: @escaping (Double) -> String,
        color: Color,
        normalRange: ClosedRange<Double>? = nil,
        unit: String,
        subtitle: String? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                
                if let subtitle = subtitle {
                    Text("- \(subtitle)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if let range = normalRange {
                    Text("Normal: \(String(format: "%.1f", range.lowerBound))-\(String(format: "%.1f", range.upperBound)) \(unit)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal)
            
            if data.isEmpty {
                Text("No data available")
                    .foregroundColor(.gray)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            } else {
                // Convert data for the graph
                let graphData = data.map { ($0.0, $0.1) }
                let crosslinkingDates = data.filter { $0.2 }.map { $0.0 }
                
                // Create a chart with the data
                KeratoconusChartView(
                    data: graphData,
                    color: color,
                    valueLabel: valueLabel,
                    normalRange: normalRange,
                    unit: unit,
                    crosslinkingDates: crosslinkingDates
                )
                .frame(height: 200)
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

// Chart view for Keratoconus data
struct KeratoconusChartView: View {
    let data: [(Date, Double)]
    let color: Color
    let valueLabel: (Double) -> String
    let normalRange: ClosedRange<Double>?
    let unit: String
    let crosslinkingDates: [Date]
    @State private var selectedPoint: Int? = nil
    
    var body: some View {
        VStack {
            Chart {
                // Plot the data points
                ForEach(Array(data.enumerated()), id: \.element.0) { index, point in
                    LineMark(
                        x: .value("Date", point.0),
                        y: .value("Value", point.1)
                    )
                    .foregroundStyle(color)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    
                    PointMark(
                        x: .value("Date", point.0),
                        y: .value("Value", point.1)
                    )
                    .foregroundStyle(color)
                    .symbolSize(selectedPoint == index ? 100 : 50)
                }
                
                // Add normal range if provided
                if let range = normalRange {
                    RuleMark(y: .value("Min", range.lowerBound))
                        .foregroundStyle(.gray.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                    
                    RuleMark(y: .value("Max", range.upperBound))
                        .foregroundStyle(.gray.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                }
                
                // Add crosslinking markers
                ForEach(crosslinkingDates, id: \.self) { date in
                    RuleMark(x: .value("CXL", date))
                        .foregroundStyle(.red)
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [2, 2]))
                        .annotation(position: .top) {
                            Text("CXL")
                                .font(.caption2)
                                .foregroundColor(.red)
                                .padding(2)
                                .background(Color(.systemBackground).opacity(0.8))
                                .cornerRadius(2)
                        }
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Rectangle()
                        .fill(Color.clear)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let xPosition = value.location.x
                                    guard let index = findClosestPoint(at: xPosition, proxy: proxy, geometry: geometry) else { return }
                                    selectedPoint = index
                                }
                                .onEnded { _ in
                                    selectedPoint = nil
                                }
                        )
                }
            }
            
            // Display selected point value
            if let selectedPoint = selectedPoint, selectedPoint < data.count {
                let point = data[selectedPoint]
                HStack {
                    Text(point.0, format: .dateTime.month().day().year())
                    Spacer()
                    Text("\(valueLabel(point.1)) \(unit)")
                        .foregroundColor(color)
                        .fontWeight(.bold)
                }
                .font(.caption)
                .padding(.top, 4)
            }
        }
    }
    
    // Helper function to find the closest data point to the touch position
    private func findClosestPoint(at xPosition: CGFloat, proxy: ChartProxy, geometry: GeometryProxy) -> Int? {
        let relativeXPosition = xPosition / geometry.size.width
        
        let plotSize = proxy.plotSize
        let xAxis = CGRect(x: 0, y: 0, width: plotSize.width, height: plotSize.height)
        
        let dateAtPosition = proxy.value(atX: relativeXPosition * xAxis.width, as: Date.self)
        
        guard let date = dateAtPosition else { return nil }
        
        var minDistance: TimeInterval = .infinity
        var closestIndex: Int?
        
        for (index, point) in data.enumerated() {
            let distance = abs(point.0.timeIntervalSince(date))
            if distance < minDistance {
                minDistance = distance
                closestIndex = index
            }
        }
        
        return closestIndex
    }
}

// Row for displaying a measurement in the list
struct MeasurementRow: View {
    let measurement: KeratoconusMeasurement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(measurement.date, format: .dateTime.month().day().year())
                    .font(.headline)
                
                Spacer()
                
                if measurement.hasCrossLinking {
                    Text("CXL")
                        .font(.caption)
                        .padding(4)
                        .background(Color.red.opacity(0.2))
                        .foregroundColor(.red)
                        .cornerRadius(4)
                }
                
                Text(measurement.eye.shortName)
                    .font(.caption)
                    .padding(4)
                    .background(Color.blue.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(4)
            }
            
            Divider()
            
            // Measurement values in a grid
            VStack(spacing: 16) {
                SharedMeasurementValueView(label: "K2", value: String(format: "%.1f", measurement.k2), unit: "D")
                SharedMeasurementValueView(label: "K Max", value: String(format: "%.1f", measurement.kMax), unit: "D")
                SharedMeasurementValueView(label: "Thinnest Pachymetry", value: "\(measurement.thinnestPachymetry)", unit: "μm")
                SharedMeasurementValueView(label: "Thickest Epithelial", value: String(format: "%.2f", measurement.thickestEpithelialSpot), unit: "μm")
                SharedMeasurementValueView(label: "Thinnest Epithelial", value: "\(measurement.thinnestEpithelialSpot)", unit: "μm")
                SharedMeasurementValueView(label: "Risk Score", value: "\(measurement.keratoconusRiskScore)", unit: "")
            }
            
            // Boolean indicators
            HStack(spacing: 16) {
                BooleanIndicator(
                    label: "Cylindrical Increase ≥1D",
                    value: measurement.documentedCylindricalIncrease
                )
                
                BooleanIndicator(
                    label: "Subjective Vision Loss",
                    value: measurement.subjectiveVisionLoss
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

// Boolean indicator view
struct BooleanIndicator: View {
    let label: String
    let value: Bool
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: value ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(value ? .green : .red)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

struct KeratoconusView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            KeratoconusView()
        }
    }
} 