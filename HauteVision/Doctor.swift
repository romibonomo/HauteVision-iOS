import Foundation
import FirebaseFirestore

struct Doctor: Identifiable, Codable {
    @DocumentID var id: String?
    let name: String
    let email: String
    let specialization: String
    let isAdmin: Bool
    
    var initials: String {
        let formatter = PersonNameComponentsFormatter()
        if let components = formatter.personNameComponents(from: name) {
            formatter.style = .abbreviated
            return formatter.string(from: components)
        }
        return ""
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case specialization
        case isAdmin
    }
    
    init(id: String? = nil, 
         name: String, 
         email: String, 
         specialization: String = "", 
         isAdmin: Bool = false) {
        self.id = id
        self.name = name
        self.email = email
        self.specialization = specialization
        self.isAdmin = isAdmin
    }
} 