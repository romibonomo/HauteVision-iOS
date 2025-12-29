//
//  ContentView.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-03-09.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct ContentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @StateObject private var adminViewModel = AdminViewModel()
    @State private var isDoctor = false
    @State private var isCheckingRole = true
    
    var body: some View {
        NavigationView {
            Group {
                if isCheckingRole {
                    // Loading view while checking role
                    VStack {
                        ProgressView()
                        Text("Loading...")
                            .padding(.top, 8)
                    }
                } else if viewModel.userSession != nil {
                    if isDoctor {
                        // Doctor view
                        AdminDashboardView()
                    } else {
                        // Patient view
                        MainTabView()
                    }
                } else {
                    // Not logged in
                    LoginView()
                }
            }
            .task {
                if viewModel.userSession != nil {
                    await checkUserRole()
                } else {
                    isCheckingRole = false
                }
            }
            .onChange(of: viewModel.userSession) { oldValue, newValue in
                if newValue != nil {
                    Task {
                        await checkUserRole()
                    }
                } else {
                    isDoctor = false
                    isCheckingRole = false
                }
            }
        }
    }
    
    private func checkUserRole() async {
        isCheckingRole = true
        
        let doctorCheck = await adminViewModel.checkIfDoctor()
        isDoctor = doctorCheck
        
        isCheckingRole = false
    }
}

struct DebugInfoView: View {
    @ObservedObject var adminViewModel: AdminViewModel
    let userID: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Current User ID: \(userID)")
                        .font(.headline)
                        .padding()
                    
                    Text("Doctors in Database: \(adminViewModel.allDoctors.count)")
                        .font(.headline)
                        .padding()
                    
                    ForEach(adminViewModel.allDoctors) { doctor in
                        VStack(alignment: .leading) {
                            Text("Doctor: \(doctor.name)")
                                .font(.headline)
                            Text("ID: \(doctor.id ?? "nil")")
                            Text("Email: \(doctor.email)")
                            Text("Specialization: \(doctor.specialization)")
                            
                            if doctor.id == userID {
                                Text("THIS IS YOU")
                                    .foregroundColor(.green)
                                    .fontWeight(.bold)
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal)
                    }
                    
                    Button("Create Test Doctor") {
                        Task {
                            await createTestDoctor()
                        }
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .padding()
                }
            }
            .navigationTitle("Debug Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .task {
                await adminViewModel.fetchAllDoctors()
            }
        }
    }
    
    func createTestDoctor() async {
        let db = Firestore.firestore()
        
        print("DEBUG: Creating test doctor with user ID: \(userID)")
        
        // Create a test doctor
        let testDoctor = Doctor(
            id: userID,  // Use current user's ID
            name: "Dr. Test Doctor",
            email: "test@example.com",
            specialization: "Testing",
            isAdmin: true
        )
        
        do {
            print("DEBUG: Encoding doctor data")
            let encodedDoctor = try Firestore.Encoder().encode(testDoctor)
            
            print("DEBUG: Writing doctor document to Firestore")
            try await db.collection("doctors").document(userID).setData(encodedDoctor)
            print("DEBUG: Doctor document created successfully")
            
            await adminViewModel.fetchAllDoctors()
        } catch {
            print("DEBUG: Error creating test doctor: \(error.localizedDescription)")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
