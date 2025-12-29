import SwiftUI

struct AdminDashboardView: View {
    @StateObject private var viewModel = AdminViewModel()
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var showingGenerateCodeSheet = false
    @State private var newAccessCode: String?
    @State private var showingCodeAlert = false
    @State private var selectedTab = 0
    @State private var showingRevokeAlert = false
    @State private var codeToRevoke: String?
    @State private var showingErrorAlert = false
    @State private var showingSignOutAlert = false
    @State private var navigateToLogin = false
    
    var body: some View {
        NavigationStack {
            VStack {
                // Doctor info header
                if let doctor = viewModel.currentDoctor {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Dr. \(doctor.name)")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(doctor.specialization)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Text(doctor.initials)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color.blue)
                            .clipShape(Circle())
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                // Tab selector
                Picker("View", selection: $selectedTab) {
                    Text("Access Codes").tag(0)
                    Text("Patients").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                if viewModel.isLoading {
                    ProgressView()
                        .padding()
                } else if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                } else {
                    // Content based on selected tab
                    if selectedTab == 0 {
                        // Access Codes List
                        List {
                            ForEach(viewModel.accessCodes) { code in
                                AccessCodeRow(code: code)
                                    .swipeActions(edge: .trailing) {
                                        if !code.isUsed {
                                            Button(role: .destructive) {
                                                codeToRevoke = code.code
                                                showingRevokeAlert = true
                                            } label: {
                                                Label("Revoke", systemImage: "trash")
                                            }
                                        }
                                    }
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                        .overlay {
                            if viewModel.accessCodes.isEmpty {
                                ContentUnavailableView(
                                    "No Access Codes",
                                    systemImage: "key.slash",
                                    description: Text("Generate access codes for your patients")
                                )
                            }
                        }
                    } else {
                        // Patients List
                        List {
                            ForEach(viewModel.patients) { patient in
                                PatientRow(patient: patient)
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                        .overlay {
                            if viewModel.patients.isEmpty {
                                ContentUnavailableView(
                                    "No Patients",
                                    systemImage: "person.slash",
                                    description: Text("You don't have any patients yet")
                                )
                            }
                        }
                    }
                }
                
                // Sign Out Button
                Button {
                    showingSignOutAlert = true
                } label: {
                    HStack {
                        Image(systemName: "arrow.left.circle.fill")
                            .foregroundColor(.white)
                        Text("Sign Out")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("Doctor Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedTab == 0 {
                        Button {
                            showingGenerateCodeSheet = true
                        } label: {
                            Label("Generate Code", systemImage: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingGenerateCodeSheet) {
                GenerateAccessCodeView(viewModel: viewModel) { code in
                    newAccessCode = code
                    showingCodeAlert = true
                    showingGenerateCodeSheet = false
                }
            }
            .alert("New Access Code", isPresented: $showingCodeAlert) {
                Button("Copy", action: {
                    if let code = newAccessCode {
                        UIPasteboard.general.string = code
                    }
                })
                Button("OK", role: .cancel) { }
            } message: {
                if let code = newAccessCode {
                    Text("Share this code with your patient: \(code)")
                }
            }
            .alert("Revoke Access Code", isPresented: $showingRevokeAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Revoke", role: .destructive) {
                    if let code = codeToRevoke {
                        Task {
                            do {
                                try await viewModel.revokeAccessCode(code)
                            } catch {
                                viewModel.errorMessage = error.localizedDescription
                                showingErrorAlert = true
                            }
                        }
                    }
                }
            } message: {
                Text("Are you sure you want to revoke this access code? This action cannot be undone.")
            }
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authViewModel.signOut()
                    navigateToLogin = true
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred")
            }
            .navigationDestination(isPresented: $navigateToLogin) {
                LoginView()
                    .navigationBarBackButtonHidden()
            }
            .task {
                // print("DEBUG: AdminDashboardView - Starting task")
                let isDoctor = await viewModel.checkIfDoctor()
                // print("DEBUG: AdminDashboardView - checkIfDoctor returned: \(isDoctor)")
                // print("DEBUG: AdminDashboardView - currentDoctor: \(String(describing: viewModel.currentDoctor))")
                
                if isDoctor {
                    // print("DEBUG: AdminDashboardView - Fetching access codes and patients")
                    await viewModel.fetchAccessCodes()
                    await viewModel.fetchPatients()
                } else {
                    // print("DEBUG: AdminDashboardView - Not a doctor, skipping fetch")
                }
            }
            .onChange(of: selectedTab) { oldValue, newValue in
                Task {
                    if newValue == 0 {
                        await viewModel.fetchAccessCodes()
                    } else {
                        await viewModel.fetchPatients()
                    }
                }
            }
        }
    }
}

struct AccessCodeRow: View {
    let code: AccessCode
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(code.code)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text(code.isUsed ? "Used" : "Available")
                    .font(.caption)
                    .padding(4)
                    .background(code.isUsed ? Color.gray.opacity(0.2) : Color.green.opacity(0.2))
                    .foregroundColor(code.isUsed ? .gray : .green)
                    .cornerRadius(4)
            }
            
            Text("Generated: \(formattedDate(code.generatedAt))")
                .font(.caption)
                .foregroundColor(.gray)
            
            Text("Expires: \(formattedDate(code.expiresAt))")
                .font(.caption)
                .foregroundColor(isExpired(code.expiresAt) ? .red : .gray)
            
            if code.isUsed, let usedAt = code.usedAt {
                Text("Used on: \(formattedDate(usedAt))")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            if let email = code.patientEmail, !email.isEmpty {
                Text("Patient: \(email)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func isExpired(_ date: Date) -> Bool {
        return date < Date()
    }
}

struct PatientRow: View {
    let patient: User
    
    var body: some View {
        HStack {
            Text(patient.initials)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Color.blue)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(patient.name)
                    .font(.headline)
                
                Text(patient.email)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
} 