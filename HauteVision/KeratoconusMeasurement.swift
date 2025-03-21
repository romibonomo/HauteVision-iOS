import Foundation
import FirebaseFirestore
import SwiftUI

struct KeratoconusMeasurement: Identifiable, Codable {
    @DocumentID var id: String?
    var uuid: UUID
    let date: Date
    let eye: EyeType // OD or OS
    let k2: Double
    let kMax: Double
    let thinnestPachymetry: Int
    let thickestEpithelialSpot: Double
    let thinnestEpithelialSpot: Int
    let keratoconusRiskScore: Int
    let documentedCylindricalIncrease: Bool
    let subjectiveVisionLoss: Bool
    let hasCrossLinking: Bool
    
    // Initialize with default values
    init(id: String? = nil,
         uuid: UUID = UUID(), 
         date: Date = Date(), 
         eye: EyeType = .OD,
         k2: Double = 0.0, 
         kMax: Double = 0.0, 
         thinnestPachymetry: Int = 0, 
         thickestEpithelialSpot: Double = 0.0, 
         thinnestEpithelialSpot: Int = 0, 
         keratoconusRiskScore: Int = 0, 
         documentedCylindricalIncrease: Bool = false, 
         subjectiveVisionLoss: Bool = false,
         hasCrossLinking: Bool = false) {
        self.id = id
        self.uuid = uuid
        self.date = date
        self.eye = eye
        self.k2 = k2
        self.kMax = kMax
        self.thinnestPachymetry = thinnestPachymetry
        self.thickestEpithelialSpot = thickestEpithelialSpot
        self.thinnestEpithelialSpot = thinnestEpithelialSpot
        self.keratoconusRiskScore = keratoconusRiskScore
        self.documentedCylindricalIncrease = documentedCylindricalIncrease
        self.subjectiveVisionLoss = subjectiveVisionLoss
        self.hasCrossLinking = hasCrossLinking
    }
    
    // Custom coding keys for Firestore
    enum CodingKeys: String, CodingKey {
        case id
        case uuid
        case date
        case eye
        case k2
        case kMax
        case thinnestPachymetry
        case thickestEpithelialSpot
        case thinnestEpithelialSpot
        case keratoconusRiskScore
        case documentedCylindricalIncrease
        case subjectiveVisionLoss
        case hasCrossLinking
    }
} 