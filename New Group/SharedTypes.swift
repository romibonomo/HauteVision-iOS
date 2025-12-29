import Foundation
import SwiftUI

// Shared enum for tracking OD and OS eyes
enum EyeType: String, Codable, CaseIterable, Identifiable {
    case OD = "OD (Right Eye)"
    case OS = "OS (Left Eye)"
    
    var id: String { self.rawValue }
    
    var shortName: String {
        switch self {
        case .OD: return "OD"
        case .OS: return "OS"
        }
    }
}

// Helper for displaying measurement values
struct SharedMeasurementValueView: View {
    let label: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.headline)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
    }
} 