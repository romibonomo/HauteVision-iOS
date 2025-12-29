import SwiftUI

// MARK: - Standalone Simple Test Chart
struct SimpleTestChart: View {
    let data: [(Date, Double, Bool)]
    let color: Color
    let selectedIndex: Int?
    let onSelectIndex: (Int) -> Void
    let onInteractionStart: () -> Void
    let onInteractionEnd: () -> Void
    let currentLanguage: Language
    
    var body: some View {
        GeometryReader { geometry in
            let chartHeight: CGFloat = 180
            let topPadding: CGFloat = 10
            let leftPadding: CGFloat = 20
            let rightPadding: CGFloat = 20
            let availableWidth = geometry.size.width - leftPadding - rightPadding
            
            VStack(spacing: 0) {
                // Chart area
                ZStack(alignment: .leading) {
                    let values = data.map { $0.1 }
                    let minValue = values.min() ?? 0
                    let maxValue = values.max() ?? 1
                    let midValue = (maxValue + minValue) / 2
                    
                    // Calculate Y position function
                    let calculateY: (Double) -> CGFloat = { value in
                        let range = maxValue - minValue
                        let adjustedRange = range < 0.1 ? max(range, 0.1) : range
                        let adjustedMinValue = range < 0.1 ? minValue - (adjustedRange - range) / 2 : minValue
                        let yScale = chartHeight / adjustedRange
                        return topPadding + chartHeight - ((value - adjustedMinValue) * yScale)
                    }
                    
                    // Grid lines
                    ForEach([minValue, midValue, maxValue], id: \.self) { value in
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(height: 1)
                            .frame(width: geometry.size.width)
                            .position(x: geometry.size.width / 2, y: calculateY(value))
                    }
                    
                    // Chart line
                    if data.count > 1 {
                        Path { path in
                            let startX = leftPadding
                            let startY = calculateY(data[0].1)
                            path.move(to: CGPoint(x: startX, y: startY))
                            
                            for i in 1..<data.count {
                                let x = leftPadding + CGFloat(i) / CGFloat(data.count - 1) * availableWidth
                                let y = calculateY(data[i].1)
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                        .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    }
                    
                    // Data points
                    ForEach(0..<data.count, id: \.self) { index in
                        let x = leftPadding + CGFloat(index) / CGFloat(max(data.count - 1, 1)) * availableWidth
                        let y = calculateY(data[index].1)
                        let isSelected = index == selectedIndex
                        
                        Circle()
                            .fill(isSelected ? Color.white : color)
                            .frame(width: isSelected ? 12 : 8, height: isSelected ? 12 : 8)
                            .overlay(
                                Circle()
                                    .stroke(color, lineWidth: isSelected ? 3 : 2)
                            )
                            .position(x: x, y: y)
                            .onTapGesture {
                                onSelectIndex(index)
                            }
                    }
                }
                .frame(height: chartHeight)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard !data.isEmpty else { return }
                            onInteractionStart()
                            let fraction = max(0, min(1, value.location.x / max(1, geometry.size.width)))
                            let idx = Int((fraction * CGFloat(max(0, data.count - 1))).rounded())
                            if idx >= 0 && idx < data.count {
                                onSelectIndex(idx)
                            }
                        }
                        .onEnded { _ in
                            onInteractionEnd()
                        }
                )
                
                // X-axis
                ZStack(alignment: .top) {
                    let step = data.count > 1 ? max(1, (data.count - 1) / 2) : 1
                    let availableWidth = geometry.size.width - 40
                    
                    ForEach(0..<data.count, id: \.self) { i in
                        if i % step == 0 || i == data.count - 1 {
                            let x = 20 + CGFloat(i) / CGFloat(max(data.count - 1, 1)) * availableWidth
                            VStack(spacing: 2) {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.5))
                                    .frame(width: 1, height: 5)
                                Text(formatDateShort(data[i].0))
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            .position(x: x, y: 15)
                        }
                    }
                }
                .frame(height: 25)
            }
        }
        .frame(height: 210)
    }
    
    private func formatDateShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        formatter.locale = Locale(identifier: currentLanguage == .french ? "fr_FR" : "en_US")
        return formatter.string(from: date)
    }
}

// MARK: - Test Chart Card Wrapper
struct SimpleTestChartCard: View {
    let title: String
    let subtitle: String
    let data: [(Date, Double, Bool)]
    let color: Color
    let unit: String
    let chartId: String
    @State private var selectedDataPointIndex: Int? = nil
    @State private var activeChartId: String? = nil
    @StateObject private var localizationManager = LocalizationManager.shared
    
    private var currentLanguage: Language {
        localizationManager.currentLanguage
    }
    
    var body: some View {
        let sortedData = data.sorted(by: { $0.0 < $1.0 })
        let isActive = activeChartId == chartId
        let displayIndex = isActive ? (selectedDataPointIndex ?? (sortedData.count - 1)) : (sortedData.count - 1)
        
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                if sortedData.indices.contains(displayIndex) {
                    let displayValue = sortedData[displayIndex].1
                    let displayDate = sortedData[displayIndex].0
                    VStack(alignment: .trailing, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(String(format: "%.1f", displayValue))
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(color)
                            Text(unit)
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.top, 4)
                        }
                        Text(formatDateFull(displayDate))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal)
            
            // Chart content
            if data.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    VStack(spacing: 8) {
                        Text("No Data")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Add measurements to see chart")
                            .font(.subheadline)
                            .foregroundColor(.gray.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                HStack(spacing: 0) {
                    // Y-axis labels with GeometryReader for proper alignment
                    GeometryReader { geometry in
                        let values = data.map { $0.1 }
                        let minValue = values.min() ?? 0
                        let maxValue = values.max() ?? 1
                        let midValue = (maxValue + minValue) / 2
                        
                        let chartHeight: CGFloat = 180
                        let topPadding: CGFloat = 10
                        
                        // Calculate Y position function (same as in SimpleTestChart)
                        let calculateY: (Double) -> CGFloat = { value in
                            let range = maxValue - minValue
                            let adjustedRange = range < 0.1 ? max(range, 0.1) : range
                            let adjustedMinValue = range < 0.1 ? minValue - (adjustedRange - range) / 2 : minValue
                            let yScale = chartHeight / adjustedRange
                            return topPadding + chartHeight - ((value - adjustedMinValue) * yScale)
                        }
                        
                        ZStack {
                            // Top value
                            Text(String(format: "%.1f", maxValue))
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .frame(maxWidth: 40, alignment: .trailing)
                                .position(x: 20, y: calculateY(maxValue))
                            
                            // Middle value
                            Text(String(format: "%.1f", midValue))
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .frame(maxWidth: 40, alignment: .trailing)
                                .position(x: 20, y: calculateY(midValue))
                            
                            // Bottom value
                            Text(String(format: "%.1f", minValue))
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .frame(maxWidth: 40, alignment: .trailing)
                                .position(x: 20, y: calculateY(minValue))
                        }
                    }
                    .frame(width: 40)
                    
                    // Simple chart
                    SimpleTestChart(
                        data: sortedData,
                        color: color,
                        selectedIndex: isActive ? selectedDataPointIndex : nil,
                        onSelectIndex: { index in
                            withAnimation(.easeInOut(duration: 0.25)) {
                                selectedDataPointIndex = index
                            }
                        },
                        onInteractionStart: {
                            activeChartId = chartId
                        },
                        onInteractionEnd: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                activeChartId = nil
                            }
                        },
                        currentLanguage: currentLanguage
                    )
                    .frame(height: 220)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
        .onAppear {
            selectedDataPointIndex = nil
            activeChartId = nil
        }
    }
    
    private func formatDateFull(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: currentLanguage == .french ? "fr_FR" : "en_US")
        return formatter.string(from: date)
    }
}

// MARK: - Test View for the Simple Chart
struct SimpleChartTestView: View {
    @StateObject private var viewModel = DryEyeViewModel()
    @StateObject private var localizationManager = LocalizationManager.shared
    @State private var selectedEye: EyeType = .OD
    
    private var currentLanguage: Language {
        localizationManager.currentLanguage
    }
    
    // Get real OSDI data from measurements
    private var osdiData: [(Date, Double, Bool)] {
        viewModel.getdryEyeQuestionnaireChartData(for: selectedEye)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Simple Chart Test")
                        .font(.title)
                        .fontWeight(.bold)
                        .padding(.top)
                    
                    Text("This is a standalone simple chart for testing y-axis alignment with real data")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    // Eye selection
                    EyeToggleView(selectedEye: $selectedEye)
                        .padding(.horizontal)
                    
                    if osdiData.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 40))
                                .foregroundColor(.gray.opacity(0.5))
                            
                            Text("No OSDI measurements found")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            Text("Add some dry eye measurements to see the chart")
                                .font(.subheadline)
                                .foregroundColor(.gray.opacity(0.8))
                                .multilineTextAlignment(.center)
                        }
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                    } else {
                        SimpleTestChartCard(
                            title: "OSDI Questionnaire",
                            subtitle: "Symptom Score",
                            data: osdiData,
                            color: .purple,
                            unit: "score",
                            chartId: "test_chart"
                        )
                    }
                    
                    Text("Check if the y-axis labels align perfectly with the grid lines")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Chart Test")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await viewModel.fetchMeasurements()
        }
        .refreshable {
            await viewModel.fetchMeasurements()
        }
    }
}

#Preview {
    SimpleChartTestView()
}
