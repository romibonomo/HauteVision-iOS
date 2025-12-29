//
//  ProfileView.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-02-10.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct ProfileView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var showDeleteConfirmation = false
    @State private var navigateToLogin = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isDeleting = false
    @State private var showChangePassword = false
    @State private var showHistory = false
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isChangingPassword = false
    @State private var showPasswordSuccess = false
    @State private var patientHistory: [PatientHistoryItem] = []
    @State private var isLoadingHistory = false
    @State private var showEditProfile = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    if viewModel.currentUser != nil {
                        VStack(spacing: 20) {
                            // Profile Picture with Initials
                            Text(viewModel.currentUser!.initials)
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 120, height: 120)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 3)
                                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                                )
                            
                            // User Info
                            VStack(spacing: 8) {
                                Text(viewModel.currentUser!.name)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                
                                Text(viewModel.currentUser!.email)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 15, x: 0, y: 5)
                        )
                        .padding(.horizontal)
                    } else {
                        // Debug information
                        VStack {
                            Text("No user data available")
                                .foregroundColor(.red)
                            if let userSession = viewModel.userSession {
                                Text("User session exists: \(userSession.uid)")
                            } else {
                                Text("No user session")
                            }
                        }
                        .padding()
                    }
                    
                    // Account Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Account Settings")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            // Change Password Button
                            Button {
                                showChangePassword = true
                            } label: {
                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(.blue)
                                        .frame(width: 24)
                                    Text("Change Password")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .font(.system(size: 14))
                                }
                                .padding()
                                .background(Color.white)
                            }
                            
                            Divider()
                                .padding(.horizontal)
                            
                            // Patient History Button
                            Button {
                                showHistory = true
                                Task {
                                    await loadPatientHistory()
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "clock.fill")
                                        .foregroundColor(.blue)
                                        .frame(width: 24)
                                    Text("View History")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .font(.system(size: 14))
                                }
                                .padding()
                                .background(Color.white)
                            }
                            
                            Divider()
                                .padding(.horizontal)
                            
                            // Sign Out Button
                            Button {
                                viewModel.signOut()
                                navigateToLogin = true
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.left.circle.fill")
                                        .foregroundColor(.blue)
                                        .frame(width: 24)
                                    Text("Sign Out")
                                        .foregroundColor(.primary)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.white)
                            }
                            
                            Divider()
                                .padding(.horizontal)
                            
                            // Delete Account Button
                            Button {
                                showDeleteConfirmation = true
                            } label: {
                                HStack {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                        .frame(width: 24)
                                    Text("Delete Account")
                                        .foregroundColor(.red)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.white)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                

                .padding(.bottom, 16)
            }
            .background(Color(.systemGray6))
            .sheet(isPresented: $showChangePassword) {
                ChangePasswordView(
                    isPresented: $showChangePassword,
                    currentPassword: $currentPassword,
                    newPassword: $newPassword,
                    confirmPassword: $confirmPassword,
                    isChangingPassword: $isChangingPassword,
                    showSuccess: $showPasswordSuccess
                )
            }
            .sheet(isPresented: $showHistory) {
                PatientHistoryView(
                    isPresented: $showHistory,
                    history: patientHistory,
                    isLoading: isLoadingHistory
                )
            }
            .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    isDeleting = true
                    Task {
                        do {
                            try await viewModel.deleteAccount()
                            navigateToLogin = true
                        } catch {
                            showError = true
                            errorMessage = error.localizedDescription
                        }
                        isDeleting = false
                    }
                }
            } message: {
                Text("Are you sure you want to delete your account? This action cannot be undone.")
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .alert("Password Changed", isPresented: $showPasswordSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your password has been successfully changed.")
            }
            .navigationDestination(isPresented: $navigateToLogin) {
                LoginView()
                    .navigationBarBackButtonHidden()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.currentUser != nil {
                        Button {
                            showEditProfile = true
                        } label: {
                            Text("Edit")
                        }
                    }
                }
            }
            .sheet(isPresented: $showEditProfile) {
                if let user = viewModel.currentUser {
                    EditProfileView(user: user)
                }
            }
        }
        .task {
            if viewModel.userSession != nil && viewModel.currentUser == nil {
                await viewModel.fetchUser()
            }
        }
    }
    
    private func loadPatientHistory() async {
        guard let userId = viewModel.currentUser?.id else { return }
        
        isLoadingHistory = true
        defer { isLoadingHistory = false }
        
        do {
            let db = Firestore.firestore()
            
            // Fetch all types of measurements
            async let transplantMeasurements = fetchTransplantMeasurements(db: db, userId: userId)
            async let fuchsMeasurements = fetchFuchsMeasurements(db: db, userId: userId)
            async let keratoconusMeasurements = fetchKeratoconusMeasurements(db: db, userId: userId)
            
            let (transplants, fuchs, keratoconus) = try await (transplantMeasurements, fuchsMeasurements, keratoconusMeasurements)
            
            // Combine all measurements into a single history array
            var history: [PatientHistoryItem] = []
            
            // Add transplant measurements
            for measurement in transplants {
                history.append(PatientHistoryItem(
                    date: measurement.date,
                    type: .transplant,
                    title: "Corneal Transplant Checkup",
                    subtitle: "\(measurement.eye.rawValue) - ECD: \(Int(measurement.ecd)) cells/mm²"
                ))
            }
            
            // Add Fuchs' measurements
            for measurement in fuchs {
                history.append(PatientHistoryItem(
                    date: measurement.date,
                    type: .fuchs,
                    title: "Fuchs' Dystrophy Checkup",
                    subtitle: "ECD: \(Int(measurement.ecd)) cells/mm², Score: \(measurement.score)"
                ))
            }
            
            // Add keratoconus measurements
            for measurement in keratoconus {
                history.append(PatientHistoryItem(
                    date: measurement.date,
                    type: .keratoconus,
                    title: "Keratoconus Checkup",
                    subtitle: "\(measurement.eye.rawValue) - Risk Score: \(measurement.keratoconusRiskScore)"
                ))
            }
            
            // Sort by date, newest first
            patientHistory = history.sorted(by: { $0.date > $1.date })
        } catch {
            print("Error loading patient history: \(error)")
            showError = true
            errorMessage = "Failed to load patient history"
        }
    }
    
    private func fetchTransplantMeasurements(db: Firestore, userId: String) async throws -> [TransplantMeasurement] {
        let snapshot = try await db.collection("transplantMeasurements")
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: TransplantMeasurement.self) }
    }
    
    private func fetchFuchsMeasurements(db: Firestore, userId: String) async throws -> [FuchsMeasurement] {
        let snapshot = try await db.collection("fuchsMeasurements")
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: FuchsMeasurement.self) }
    }
    
    private func fetchKeratoconusMeasurements(db: Firestore, userId: String) async throws -> [KeratoconusMeasurement] {
        let snapshot = try await db.collection("keratoconusMeasurements")
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: KeratoconusMeasurement.self) }
    }
}

struct PatientHistoryItem: Identifiable {
    let id = UUID()
    let date: Date
    let type: MeasurementType
    let title: String
    let subtitle: String
    
    enum MeasurementType {
        case transplant
        case fuchs
        case keratoconus
        
        var icon: String {
            switch self {
            case .transplant: return "eye.fill"
            case .fuchs: return "eye.circle.fill"
            case .keratoconus: return "eye.triangle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .transplant: return .blue
            case .fuchs: return .green
            case .keratoconus: return .orange
            }
        }
    }
}

struct PatientHistoryView: View {
    @Binding var isPresented: Bool
    let history: [PatientHistoryItem]
    let isLoading: Bool
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                } else if history.isEmpty {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock",
                        description: Text("Your measurement history will appear here")
                    )
                } else {
                    List {
                        ForEach(history) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: item.type.icon)
                                        .foregroundColor(item.type.color)
                                    
                                    Text(item.title)
                                        .font(.headline)
                                    
                                    Spacer()
                                    
                                    Text(item.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                
                                Text(item.subtitle)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(InsetGroupedListStyle())
                }
            }
            .navigationTitle("Patient History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct ChangePasswordView: View {
    @Binding var isPresented: Bool
    @Binding var currentPassword: String
    @Binding var newPassword: String
    @Binding var confirmPassword: String
    @Binding var isChangingPassword: Bool
    @Binding var showSuccess: Bool
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("Current Password", text: $currentPassword)
                    SecureField("New Password", text: $newPassword)
                    SecureField("Confirm New Password", text: $confirmPassword)
                }
                
                if showError {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            await changePassword()
                        }
                    }
                    .disabled(!isValid || isChangingPassword)
                }
            }
        }
    }
    
    private var isValid: Bool {
        !currentPassword.isEmpty &&
        !newPassword.isEmpty &&
        !confirmPassword.isEmpty &&
        newPassword == confirmPassword &&
        newPassword.count >= 6
    }
    
    private func changePassword() async {
        guard isValid else { return }
        
        isChangingPassword = true
        showError = false
        
        do {
            try await viewModel.changePassword(currentPassword: currentPassword, newPassword: newPassword)
            currentPassword = ""
            newPassword = ""
            confirmPassword = ""
            isPresented = false
            showSuccess = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isChangingPassword = false
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(AuthViewModel())
    }
}

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Privacy Policy")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Last updated: 2025-03-03")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Welcome to Haute Vision Ophthalmology Clinic")
                        .font(.headline)
                    Text("Your privacy is important to us. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you visit our website www.hautevision.com. Please read this policy carefully. If you do not agree with the terms of this Privacy Policy, please do not access the site.")
                        .fixedSize(horizontal: false, vertical: true)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Information We Collect")
                            .font(.headline)
                        
                        Text("We may collect personal information that you provide directly to us when you:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint("Schedule an appointment")
                            BulletPoint("Fill out a contact form")
                            BulletPoint("Subscribe to our newsletter")
                            BulletPoint("Communicate with us via email or other means")
                        }
                        
                        Text("The personal information we collect may include:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint("Name")
                            BulletPoint("Email address")
                            BulletPoint("Phone number")
                            BulletPoint("Date of birth")
                            BulletPoint("Medical information relevant to your inquiry")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Automatically Collected Information")
                            .font(.headline)
                        
                        Text("When you visit our website, we may also collect certain information automatically, such as:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint("IP address")
                            BulletPoint("Browser type")
                            BulletPoint("Pages visited and time spent on our site")
                            BulletPoint("Referring website")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("How We Use Your Information")
                            .font(.headline)
                        
                        Text("We use the information we collect for various purposes, including to:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint("Schedule and confirm appointments")
                            BulletPoint("Respond to your inquiries")
                            BulletPoint("Improve our website and services")
                            BulletPoint("Send you promotional materials, if you have opted in")
                            BulletPoint("Comply with legal obligations")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sharing Your Information")
                            .font(.headline)
                        
                        Text("We do not sell or rent your personal information to third parties. However, we may share your information with:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint("Service providers who help us operate our website and manage appointments")
                            BulletPoint("Legal authorities if required by law")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Data Security")
                            .font(.headline)
                        
                        Text("We implement appropriate technical and organizational measures to protect your personal data from unauthorized access, disclosure, alteration, and destruction.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Rights")
                            .font(.headline)
                        
                        Text("You have the right to:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint("Access the personal data we hold about you")
                            BulletPoint("Request corrections to any inaccurate or incomplete information")
                            BulletPoint("Withdraw consent for marketing communications")
                            BulletPoint("Request the deletion of your data, subject to legal requirements")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Cookies and Tracking Technologies")
                            .font(.headline)
                        
                        Text("Our website may use cookies and similar tracking technologies to enhance your browsing experience. You can set your browser to refuse cookies or alert you when cookies are being sent.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Third-Party Links")
                            .font(.headline)
                        
                        Text("Our website may contain links to third-party websites. We are not responsible for the privacy practices of these websites.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Contact Us")
                            .font(.headline)
                        
                        Text("If you have any questions about this Privacy Policy, please contact us at:")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Haute Vision Ophthalmology Clinic")
                            Text("5139 de Courtrai Avenue, Suite 311")
                            Text("Montreal, H3W 0A9")
                            Text("514-782-8282")
                            Text("admin@hautevision.com")
                        }
                        .font(.subheadline)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Changes to This Privacy Policy")
                            .font(.headline)
                        
                        Text("We may update this Privacy Policy from time to time. The updated version will be indicated by an updated \"Last updated\" date and will be effective as soon as it is accessible.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("By using our website, you consent to the terms of this Privacy Policy.")
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text("Thank you for trusting Haute Vision Ophthalmology Clinic with your personal information")
                            .fontWeight(.bold)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Helper view for bullet points
struct BulletPoint: View {
    let text: String
    
    init(_ text: String) {
        self.text = text
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .foregroundColor(.gray)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
