import Foundation
import FirebaseFirestore

struct AccessCode: Identifiable, Codable {
    @DocumentID var id: String?
    let code: String
    let generatedBy: String
    let generatedAt: Date
    let expiresAt: Date
    var isUsed: Bool
    var usedAt: Date?
    var patientEmail: String?
    var patientId: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case code
        case generatedBy
        case generatedAt
        case expiresAt
        case isUsed
        case usedAt
        case patientEmail
        case patientId
    }
    
    init(id: String? = nil, 
         code: String, 
         generatedBy: String, 
         generatedAt: Date = Date(), 
         expiresAt: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date())!, 
         isUsed: Bool = false, 
         usedAt: Date? = nil, 
         patientEmail: String? = nil, 
         patientId: String? = nil) {
        self.id = id
        self.code = code
        self.generatedBy = generatedBy
        self.generatedAt = generatedAt
        self.expiresAt = expiresAt
        self.isUsed = isUsed
        self.usedAt = usedAt
        self.patientEmail = patientEmail
        self.patientId = patientId
    }
} 