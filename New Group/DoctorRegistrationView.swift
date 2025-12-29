import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct DoctorRegistrationView: View {
    @State private var email = ""
    @State private var fullname = ""
    @State private var specialization = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var adminCode = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isRegistering = false
    @State private var showSuccess = false
    @State private var navigateToMain = false
    @Environment(\.dismiss) var dismiss
    
    // This should be a secure admin code that only you know
    private let correctAdminCode = "JChoremis2025!"
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Doctor Registration")
                        .font(.title)
                        .fontWeight(.bold)
                        .padding(.top)
                    
                    Text("Create a new doctor account")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    VStack(spacing: 24) {
                        InputView(text: $fullname, title: "Full Name", placeholder: "Enter doctor's full name")
                        
                        InputView(text: $email, title: "Email Address", placeholder: "name@example.com")
                            .autocapitalization(.none)
                        
                        InputView(text: $specialization, title: "Specialization", placeholder: "Enter medical specialization")
                        
                        InputView(text: $password, title: "Password", placeholder: "Enter password", isSecureField: true)
                            .autocapitalization(.none)
                        
                        ZStack(alignment: .trailing) {
                            InputView(text: $confirmPassword, title: "Confirm Password", placeholder: "Confirm password", isSecureField: true, showToggle: false)
                            
                            if !password.isEmpty && !confirmPassword.isEmpty {
                                if password == confirmPassword {
                                    Image(systemName: "checkmark.circle.fill")
                                        .imageScale(.large)
                                        .fontWeight(.bold)
                                        .foregroundColor(Color(.systemGreen))
                                } else {
                                    Image(systemName: "xmark.circle.fill")
                                        .imageScale(.large)
                                        .fontWeight(.bold)
                                        .foregroundColor(Color(.systemRed))
                                }
                            }
                        }
                        
                        InputView(text: $adminCode, title: "Admin Code", placeholder: "Enter admin authorization code", isSecureField: true)
                            .autocapitalization(.none)
                    }
                    .padding(.horizontal)
                    
                    if showError {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding(.top, 8)
                    }
                    
                    Button {
                        registerDoctor()
                    } label: {
                        HStack {
                            if isRegistering {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("REGISTER DOCTOR")
                                    .fontWeight(.semibold)
                                Image(systemName: "arrow.right")
                            }
                        }
                        .foregroundColor(.white)
                        .frame(width: UIScreen.main.bounds.width - 32, height: 48)
                    }
                    .background(Color.blue)
                    .disabled(!formIsValid || isRegistering)
                    .opacity((formIsValid && !isRegistering) ? 1.0 : 0.5)
                    .cornerRadius(10)
                    .padding(.top, 24)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Doctor Registered", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("The doctor account has been successfully created.")
            }
        }
    }
    
    private var formIsValid: Bool {
        return !email.isEmpty
            && email.contains("@")
            && !password.isEmpty
            && password.count > 5
            && confirmPassword == password
            && !fullname.isEmpty
            && !specialization.isEmpty
            && adminCode == correctAdminCode
    }
    
    private func registerDoctor() {
        guard formIsValid else { return }
        
        if adminCode != correctAdminCode {
            showError = true
            errorMessage = "Invalid admin code. You are not authorized to create doctor accounts."
            return
        }
        
        print("DEBUG: Starting doctor registration for \(email)")
        isRegistering = true
        showError = false
        
        Task {
            do {
                // 1. Create Firebase Auth account
                print("DEBUG: Creating Firebase Auth account")
                let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
                let uid = authResult.user.uid
                print("DEBUG: Auth account created with UID: \(uid)")
                
                // 2. Create doctor document in Firestore
                print("DEBUG: Creating doctor document in Firestore")
                let doctor = Doctor(
                    id: uid,
                    name: fullname,
                    email: email,
                    specialization: specialization,
                    isAdmin: true
                )
                
                let encodedDoctor = try Firestore.Encoder().encode(doctor)
                try await Firestore.firestore().collection("doctors").document(uid).setData(encodedDoctor)
                print("DEBUG: Doctor document created successfully")
                
                // 3. Sign in the newly created doctor account
                print("DEBUG: Signing in the new doctor account")
                try await Auth.auth().signIn(withEmail: email, password: password)
                print("DEBUG: Successfully signed in as doctor")
                
                await MainActor.run {
                    isRegistering = false
                    showSuccess = true
                    navigateToMain = true
                }
            } catch {
                print("DEBUG: Doctor registration failed with error: \(error.localizedDescription)")
                await MainActor.run {
                    isRegistering = false
                    showError = true
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

#Preview {
    DoctorRegistrationView()
} 