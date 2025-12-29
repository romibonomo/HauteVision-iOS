import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

@MainActor
class AdminViewModel: ObservableObject {
    @Published var currentDoctor: Doctor?
    @Published var accessCodes: [AccessCode] = []
    @Published var patients: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var allDoctors: [Doctor] = []
    
    private let db = Firestore.firestore()
    
    // Check if current user is a doctor
    func checkIfDoctor() async -> Bool {
        guard let uid = Auth.auth().currentUser?.uid else { 
            // print("DEBUG: checkIfDoctor - No current user")
            return false 
        }
        
        // print("DEBUG: checkIfDoctor - Checking if user \(uid) is a doctor")
        
        do {
            let docRef = db.collection("doctors").document(uid)
            // print("DEBUG: checkIfDoctor - Fetching doctor document")
            let snapshot = try await docRef.getDocument()
            
            // print("DEBUG: checkIfDoctor - Document exists: \(snapshot.exists)")
            
            if snapshot.exists {
                // print("DEBUG: checkIfDoctor - Document data: \(snapshot.data() ?? [:])")
                
                if let doctor = try? snapshot.data(as: Doctor.self) {
                    // print("DEBUG: checkIfDoctor - Successfully decoded doctor: \(doctor.name)")
                    self.currentDoctor = doctor
                    return true
                } else {
                    // print("DEBUG: checkIfDoctor - Failed to decode doctor data")
                }
            }
            return false
        } catch {
            print("DEBUG: Error checking if user is doctor: \(error.localizedDescription)")
            return false
        }
    }
    
    // Fetch all doctors (for debugging)
    func fetchAllDoctors() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // print("DEBUG: Starting to fetch doctors")
            let snapshot = try await db.collection("doctors").getDocuments()
            // print("DEBUG: Got snapshot with \(snapshot.documents.count) documents")
            
            let doctors = snapshot.documents.compactMap { document -> Doctor? in
                do {
                    let doctor = try document.data(as: Doctor.self)
                    // print("DEBUG: Successfully decoded doctor: \(doctor.name)")
                    return doctor
                } catch {
                    print("DEBUG: Failed to decode doctor document \(document.documentID): \(error.localizedDescription)")
                    // print("DEBUG: Document data: \(document.data())")
                    return nil
                }
            }
            
            self.allDoctors = doctors
            // print("DEBUG: Found \(doctors.count) doctors")
            // for doctor in doctors {
            //     print("DEBUG: Doctor - ID: \(doctor.id ?? "nil"), Name: \(doctor.name), Email: \(doctor.email)")
            // }
        } catch {
            print("DEBUG: Error fetching doctors: \(error.localizedDescription)")
            self.errorMessage = "Failed to load doctors"
        }
    }
    
    // Generate a new access code
    func generateAccessCode() async throws -> String {
        guard let doctorId = currentDoctor?.id else {
            // print("DEBUG: generateAccessCode - No doctor ID available")
            throw NSError(domain: "AdminError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Not authenticated as a doctor"])
        }
        
        // print("DEBUG: generateAccessCode - Using doctor ID: \(doctorId)")
        
        isLoading = true
        defer { isLoading = false }
        
        // Generate a unique, secure code
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let codeLength = 8
        let code = String((0..<codeLength).map{ _ in letters.randomElement()! })
        // print("DEBUG: generateAccessCode - Generated code: \(code)")
        
        // Create access code document
        let accessCode = AccessCode(
            code: code,
            generatedBy: doctorId,
            generatedAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
            isUsed: false
        )
        
        do {
            // print("DEBUG: generateAccessCode - Encoding access code")
            let encodedCode = try Firestore.Encoder().encode(accessCode)
            
            // print("DEBUG: generateAccessCode - Writing to Firestore")
            try await db.collection("accessCodes").document(code).setData(encodedCode)
            // print("DEBUG: generateAccessCode - Successfully wrote to Firestore")
            
            // print("DEBUG: generateAccessCode - Fetching access codes")
            await fetchAccessCodes()
            // print("DEBUG: generateAccessCode - Returning code: \(code)")
            return code
        } catch {
            print("DEBUG: Error generating access code: \(error.localizedDescription)")
            throw error
        }
    }
    
    // Fetch all access codes generated by this doctor
    func fetchAccessCodes() async {
        guard let doctorId = currentDoctor?.id else { 
            // print("DEBUG: fetchAccessCodes - No doctor ID available")
            return 
        }
        
        // print("DEBUG: fetchAccessCodes - Using doctor ID: \(doctorId)")
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // print("DEBUG: fetchAccessCodes - Starting Firestore query")
            
            // Simpler query that doesn't require an index
            let snapshot = try await db.collection("accessCodes")
                .whereField("generatedBy", isEqualTo: doctorId)
                .getDocuments()
            
            // print("DEBUG: fetchAccessCodes - Got \(snapshot.documents.count) documents")
            
            let codes = snapshot.documents.compactMap { document -> AccessCode? in
                do {
                    let code = try document.data(as: AccessCode.self)
                    // print("DEBUG: fetchAccessCodes - Successfully decoded access code: \(code.code)")
                    return code
                } catch {
                    print("DEBUG: fetchAccessCodes - Failed to decode access code document \(document.documentID): \(error.localizedDescription)")
                    // print("DEBUG: fetchAccessCodes - Document data: \(document.data())")
                    return nil
                }
            }
            
            // Sort the codes manually
            let sortedCodes = codes.sorted { $0.generatedAt > $1.generatedAt }
            
            // print("DEBUG: fetchAccessCodes - Successfully decoded \(codes.count) access codes")
            self.accessCodes = sortedCodes
        } catch {
            print("DEBUG: Error fetching access codes: \(error.localizedDescription)")
            self.errorMessage = "Failed to load access codes"
        }
    }
    
    // Fetch patients who have used this doctor's access codes
    func fetchPatients() async {
        guard let doctorId = currentDoctor?.id else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // First get all used access codes by this doctor
            let codesSnapshot = try await db.collection("accessCodes")
                .whereField("generatedBy", isEqualTo: doctorId)
                .whereField("isUsed", isEqualTo: true)
                .getDocuments()
            
            // Extract patient IDs
            let patientIds = codesSnapshot.documents.compactMap { document -> String? in
                if let data = document.data()["patientId"] as? String, !data.isEmpty {
                    return data
                }
                return nil
            }
            
            // If no patients, return empty array
            if patientIds.isEmpty {
                self.patients = []
                return
            }
            
            // Fetch patient documents
            var patients: [User] = []
            for patientId in patientIds {
                let userDoc = try await db.collection("users").document(patientId).getDocument()
                if let user = try? userDoc.data(as: User.self) {
                    patients.append(user)
                }
            }
            
            self.patients = patients
        } catch {
            print("DEBUG: Error fetching patients: \(error.localizedDescription)")
            self.errorMessage = "Failed to load patients"
        }
    }
    
    // Revoke an access code
    func revokeAccessCode(_ code: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Check if code exists and belongs to this doctor
            let docRef = db.collection("accessCodes").document(code)
            let snapshot = try await docRef.getDocument()
            
            guard let data = snapshot.data(),
                  let generatedBy = data["generatedBy"] as? String,
                  let doctorId = currentDoctor?.id,
                  generatedBy == doctorId else {
                throw NSError(domain: "AdminError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Access code not found or not authorized to revoke"])
            }
            
            // If code is already used, we can't revoke it
            if let isUsed = data["isUsed"] as? Bool, isUsed {
                throw NSError(domain: "AdminError", code: -3, userInfo: [NSLocalizedDescriptionKey: "Cannot revoke an access code that has already been used"])
            }
            
            // Delete the access code
            try await docRef.delete()
            await fetchAccessCodes()
        } catch {
            print("DEBUG: Error revoking access code: \(error.localizedDescription)")
            throw error
        }
    }
} 