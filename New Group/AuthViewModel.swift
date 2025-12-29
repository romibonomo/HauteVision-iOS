//
//  AuthViewModel.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-02-10.
//

import Foundation
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Network
import SwiftUI

protocol AuthenticationFormProtocol {
    var formIsValid: Bool { get }
}

@MainActor
class AuthViewModel: ObservableObject {
    @Published var userSession: FirebaseAuth.User?
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var networkAvailable = true
    @Published var error: Error?
    private let monitor = NWPathMonitor()
    
    init() {
        self.userSession = Auth.auth().currentUser
        setupNetworkMonitoring()
        
        Task{
            await fetchUser()
        }
    }
    
    private func setupNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            Task { @MainActor in
                self.networkAvailable = path.status == .satisfied
            }
        }
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
    
    func signIn(withEmail email: String, password: String) async throws {
        guard networkAvailable else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            self.userSession = result.user
            await fetchUser()
        } catch {
            print("DEBUG: Failed to log in with error: \(error.localizedDescription)")
            throw error
        }
    }
    
    func createUser(fullname: String, withEmail email: String, password: String, accessCode: String? = nil) async throws {
        guard networkAvailable else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        }
        
        print("DEBUG: Starting user creation process for email: \(email)")
        isLoading = true
        defer { isLoading = false }
        
        // If access code is provided, verify it first
        if let code = accessCode {
            print("DEBUG: Verifying access code: \(code)")
            let isValid = try await verifyAccessCode(code)
            if !isValid {
                print("DEBUG: Invalid access code")
                throw NSError(domain: "AuthError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Invalid access code. Please check with your doctor."])
            }
            print("DEBUG: Access code verified successfully")
        }
        
        do {
            print("DEBUG: Creating Firebase Auth user")
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            self.userSession = result.user
            print("DEBUG: Firebase Auth user created with UID: \(result.user.uid)")
            
            // Create user with the new initializer
            let user = User(
                name: fullname.trimmingCharacters(in: .whitespacesAndNewlines),
                email: email
            )
            
            print("DEBUG: Encoding user data for Firestore")
            let encodedUser = try Firestore.Encoder().encode(user)
            
            // Use the Firebase user UID directly since it's guaranteed to be non-nil
            print("DEBUG: Attempting to write user document to Firestore")
            try await Firestore.firestore().collection("users").document(result.user.uid).setData(encodedUser)
            print("DEBUG: Successfully wrote user document to Firestore")
            
            // If access code was provided, mark it as used
            if let code = accessCode {
                print("DEBUG: Marking access code as used")
                try await markAccessCodeAsUsed(code, email: email, userId: result.user.uid)
                print("DEBUG: Access code marked as used")
            }
            
            print("DEBUG: Fetching user data")
            await fetchUser()
            print("DEBUG: User creation process completed successfully")
        } catch {
            print("DEBUG: Failed to create user with error: \(error.localizedDescription)")
            let nsError = error as NSError
            if nsError.domain == AuthErrorDomain {
                switch nsError.code {
                case AuthErrorCode.emailAlreadyInUse.rawValue:
                    print("DEBUG: Email already in use")
                    throw NSError(
                        domain: "AuthError",
                        code: AuthErrorCode.emailAlreadyInUse.rawValue,
                        userInfo: [
                            NSLocalizedDescriptionKey: "This email is already registered. Redirecting you to sign in...",
                            "email": email
                        ]
                    )
                default:
                    throw error
                }
            } else {
                throw error
            }
        }
    }
    
    // Verify the access code with Firestore
    private func verifyAccessCode(_ code: String) async throws -> Bool {
        // print("DEBUG: Verifying access code: \(code)")
        
        let db = Firestore.firestore()
        let docRef = db.collection("accessCodes").document(code.uppercased())
        
        let document = try await docRef.getDocument()
        
        guard document.exists,
              let data = document.data(),
              let isUsed = data["isUsed"] as? Bool,
              !isUsed else {
            return false
        }
        
        // Check if code is expired
        if let expiresAt = data["expiresAt"] as? Timestamp,
           expiresAt.dateValue() < Date() {
            return false
        }
        
        return true
    }
    
    // Mark the access code as used
    private func markAccessCodeAsUsed(_ code: String, email: String, userId: String) async throws {
        let db = Firestore.firestore()
        try await db.collection("accessCodes").document(code.uppercased())
            .updateData([
                "isUsed": true,
                "usedAt": Timestamp(),
                "patientEmail": email,
                "patientId": userId
            ])
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            self.userSession = nil
            self.currentUser = nil
        } catch {
            print("DEBUG: Failed to sign out user with error: \(error.localizedDescription)")
        }
    }
    
    func resetPassword(email: String) async throws {
        guard networkAvailable else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            print("DEBUG: Failed to send password reset email with error: \(error.localizedDescription)")
            throw error
        }
    }
    
    func deleteAccount() async throws {
        guard networkAvailable else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        }
        
        guard let user = Auth.auth().currentUser else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        
        do {
            // Delete user data from Firestore
            try await Firestore.firestore().collection("users").document(user.uid).delete()
            
            // Delete the user account from Firebase Auth
            try await user.delete()
            
            // Sign out and clear local state
            await MainActor.run {
                self.signOut()
            }
        } catch {
            print("DEBUG: Failed to delete account with error: \(error.localizedDescription)")
            throw error
        }
    }
    
    func fetchUser() async {
        guard networkAvailable else { 
            print("DEBUG: Network not available")
            return 
        }
        guard let uid = Auth.auth().currentUser?.uid else {
            print("DEBUG: No current user UID available")
            await MainActor.run {
                self.currentUser = nil
            }
            return
        }
        
        print("DEBUG: Starting to fetch user data for UID: \(uid)")
        
        do {
            let db = Firestore.firestore()
            
            // First check if user is a doctor
            let doctorRef = db.collection("doctors").document(uid)
            let doctorSnapshot = try await doctorRef.getDocument()
            
            if doctorSnapshot.exists {
                print("DEBUG: User is a doctor, setting currentUser to nil")
                await MainActor.run {
                    self.currentUser = nil
                }
                return
            }
            
            print("DEBUG: User is not a doctor, fetching user data")
            let docRef = db.collection("users").document(uid)
            let snapshot = try await docRef.getDocument()
            
            guard snapshot.exists else {
                print("DEBUG: User document does not exist")
                await MainActor.run {
                    self.currentUser = nil
                }
                return
            }
            
            print("DEBUG: User document exists, attempting to decode")
            if let data = snapshot.data() {
                let name = data["name"] as? String ?? ""
                let email = data["email"] as? String ?? ""
                
                let user = User(name: name, email: email)
                print("DEBUG: Successfully decoded user: \(user.name)")
                await MainActor.run {
                    self.currentUser = user
                }
            } else {
                print("DEBUG: No data in user document")
                await MainActor.run {
                    self.currentUser = nil
                }
            }
        } catch {
            print("DEBUG: Error in fetchUser: \(error.localizedDescription)")
            await MainActor.run {
                self.currentUser = nil
            }
        }
    }
    
    func changePassword(currentPassword: String, newPassword: String) async throws {
        guard networkAvailable else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        }
        
        guard let user = Auth.auth().currentUser,
              let email = user.email else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Reauthenticate user before changing password
            let credential = EmailAuthProvider.credential(withEmail: email, password: currentPassword)
            try await user.reauthenticate(with: credential)
            
            // Change password
            try await user.updatePassword(to: newPassword)
        } catch {
            print("DEBUG: Failed to change password with error: \(error.localizedDescription)")
            throw error
        }
    }
    
    func updateUserProfile(name: String, email: String) async throws {
        guard networkAvailable else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        }
        
        guard let user = Auth.auth().currentUser else {
            throw NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Update user document in Firestore with just the name
            let updatedUser = User(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                email: user.email ?? email
            )
            let encodedUser = try Firestore.Encoder().encode(updatedUser)
            try await Firestore.firestore().collection("users").document(user.uid).setData(encodedUser)
            
            // Update local user state
            await MainActor.run {
                self.currentUser = updatedUser
            }
        } catch {
            print("DEBUG: Failed to update profile with error: \(error.localizedDescription)")
            throw error
        }
    }
    
    deinit {
        monitor.cancel()
    }
}
