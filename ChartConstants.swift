import SwiftUI

// MARK: - Chart Layout Constants
struct ChartConstants {
    // Y-axis constants
    static let yAxisWidth: CGFloat = 50
    static let yAxisLabelWidth: CGFloat = 40
    static let yAxisLabelPadding: CGFloat = 5
    
    // Chart area constants
    static let chartHorizontalPadding: CGFloat = 20
    static let chartTopPadding: CGFloat = 15
    static let chartBottomPadding: CGFloat = 30
    static let chartHeightRatio: CGFloat = 0.85
    
    // Touch interaction constants
    static let touchTargetSize: CGFloat = 44
    static let dataPointSize: CGFloat = 6
    static let selectedDataPointSize: CGFloat = 10
    static let selectedDataPointBorderSize: CGFloat = 16
    
    // Grid line constants
    static let gridLineOpacity: CGFloat = 0.3
    static let verticalGridLineOpacity: CGFloat = 0.15
    static let gridLineDashPattern: [CGFloat] = [4, 4]
    
    // Chart styling constants
    static let chartLineWidth: CGFloat = 2
    static let chartCornerRadius: CGFloat = 12
    static let chartShadowRadius: CGFloat = 5
    static let chartShadowOpacity: CGFloat = 0.05
    
    // X-axis constants
    static let xAxisHeight: CGFloat = 25
    static let xAxisLabelRotation: Double = -45
    static let xAxisTickHeight: CGFloat = 5
    
    // Animation constants
    static let selectionAnimationDuration: Double = 0.25
    static let selectionAnimationType: Animation = .easeInOut(duration: 0.25)
}

// MARK: - Chart Layout Helper
struct ChartLayoutHelper {
    static func calculateChartArea(geometry: GeometryProxy) -> (width: CGFloat, height: CGFloat, startX: CGFloat) {
        let availableWidth = geometry.size.width - ChartConstants.yAxisWidth
        let chartHeight = geometry.size.height * ChartConstants.chartHeightRatio
        let startX = ChartConstants.yAxisWidth + ChartConstants.chartHorizontalPadding
        
        return (width: availableWidth - ChartConstants.chartHorizontalPadding, height: chartHeight, startX: startX)
    }
    
    static func calculateYPosition(value: Double, minValue: Double, maxValue: Double, chartHeight: CGFloat, topPadding: CGFloat) -> CGFloat {
        let range = maxValue - minValue
        let adjustedRange = range < 0.1 ? max(range, 0.1) : range
        let adjustedMinValue = range < 0.1 ? minValue - (adjustedRange - range) / 2 : minValue
        let yScale = chartHeight / adjustedRange
        return topPadding + chartHeight - ((value - adjustedMinValue) * yScale)
    }
    
    static func calculateXPosition(index: Int, totalCount: Int, availableWidth: CGFloat, startX: CGFloat) -> CGFloat {
        guard totalCount > 1 else { return startX }
        let t = CGFloat(index) / CGFloat(totalCount - 1)
        return startX + t * availableWidth
    }
}
