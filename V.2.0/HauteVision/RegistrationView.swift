//
//  RegistrationView.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-02-10.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct RegistrationView: View {
    @StateObject var viewModel = AuthViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var fullName = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isRegistering = false
    @State private var navigateToMain = false
    
    // Validation states
    @State private var emailValidationMessage: String?
    @State private var passwordValidationMessage: String?
    @State private var nameValidationMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack {
                // Image
                Image("HauteVision")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .padding(.vertical, 24)
                
                // Form fields
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        InputView(text: $email,
                                 title: "email_address".localized(),
                                 placeholder: "email_address_placeholder".localized(),
                                 isSecureField: false)
                            .textInputAutocapitalization(.never)
                            .disabled(isRegistering)
                            .onChange(of: email) { _, newValue in
                                validateEmail(newValue)
                            }
                        
                        if let message = emailValidationMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(message.contains("valid") ? Color(red: 68/255, green: 55/255, blue: 235/255) : .red)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        InputView(text: $fullName,
                                 title: "full_name".localized(),
                                 placeholder: "enter_your_full_name".localized(),
                                 isSecureField: false)
                            .disabled(isRegistering)
                            .onChange(of: fullName) { _, newValue in
                                validateName(newValue)
                            }
                        
                        if let message = nameValidationMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(message.contains("valid") ? Color(red: 68/255, green: 55/255, blue: 235/255) : .red)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        InputView(text: $password,
                                 title: "password_title".localized(),
                                 placeholder: "enter_your_password".localized(),
                                 isSecureField: true)
                            .disabled(isRegistering)
                            .onChange(of: password) { _, newValue in
                                validatePassword(newValue)
                            }
                        
                        if let message = passwordValidationMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(message.contains("valid") ? Color(red: 68/255, green: 55/255, blue: 235/255) : .red)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        InputView(text: $confirmPassword,
                                 title: "confirm_password".localized(),
                                 placeholder: "confirm_your_password".localized(),
                                 isSecureField: true)
                            .disabled(isRegistering)
                        
                        if !confirmPassword.isEmpty {
                            Text(password == confirmPassword ? "passwords_match".localized() : "passwords_do_not_match".localized())
                                .font(.caption)
                                .foregroundColor(password == confirmPassword ? Color(red: 68/255, green: 55/255, blue: 235/255) : .red)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Sign up button
                Button {
                    handleRegistration()
                } label: {
                    HStack {
                        if isRegistering {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(LocalizedStringKey.signUp.localized())
                                .fontWeight(.semibold)
                            Image(systemName: "arrow.right")
                        }
                    }
                    .foregroundColor(.white)
                    .frame(width: UIScreen.main.bounds.width - 32, height: 48)
                    .background(Color(red: 68/255, green: 55/255, blue: 235/255))
                    .cornerRadius(10)
                    .padding(.top, 24)
                }
                .disabled(!formIsValid || isRegistering)
                .opacity((formIsValid && !isRegistering) ? 1.0 : 0.5)
                
                Spacer()
                
                // Sign in button
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 3) {
                        Text(LocalizedStringKey.alreadyHaveAccount.localized())
                            .foregroundColor(.secondary)
                        Text(LocalizedStringKey.signIn.localized())
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 68/255, green: 55/255, blue: 235/255))
                    }
                    .font(.system(size: 14))
                }
                .disabled(isRegistering)
            }
            .navigationDestination(isPresented: $navigateToMain) {
                MainTabView()
                    .navigationBarBackButtonHidden()
            }
        }
        .alert(LocalizedStringKey.error.localized(), isPresented: $showingAlert) {
            Button(LocalizedStringKey.ok.localized(), role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func validateEmail(_ email: String) {
        if email.isEmpty {
            emailValidationMessage = nil
        } else if !email.contains("@") || !email.contains(".") {
            emailValidationMessage = "please_enter_valid_email_address".localized()
        } else {
            emailValidationMessage = nil
        }
    }
    
    private func validateName(_ name: String) {
        if name.isEmpty {
            nameValidationMessage = nil
        } else if name.count < 2 {
            nameValidationMessage = "name_too_short".localized()
        } else {
            nameValidationMessage = nil
        }
    }
    
    private func validatePassword(_ password: String) {
        if password.isEmpty {
            passwordValidationMessage = nil
        } else if password.count < 6 {
            passwordValidationMessage = "password_must_be_at_least_6_characters".localized()
        } else {
            passwordValidationMessage = nil
        }
    }
    
    private func handleRegistration() {
        guard !isRegistering else { return }
        
        isRegistering = true
        
        Task {
            do {
                try await viewModel.createUser(
                    withEmail: email,
                    password: password,
                    name: fullName
                )
                await MainActor.run {
                    isRegistering = false
                    navigateToMain = true
                }
            } catch {
                await MainActor.run {
                    isRegistering = false
                    handleRegistrationError(error)
                }
            }
        }
    }
    
    private func handleRegistrationError(_ error: Error) {
        let nsError = error as NSError
        
        if nsError.domain == AuthErrorDomain {
            switch nsError.code {
            case AuthErrorCode.emailAlreadyInUse.rawValue:
                alertMessage = "email_already_registered_sign_in".localized()
            case AuthErrorCode.invalidEmail.rawValue:
                alertMessage = "please_enter_valid_email_address".localized()
            case AuthErrorCode.weakPassword.rawValue:
                alertMessage = "password_too_weak".localized()
            default:
                alertMessage = "failed_to_create_account".localized()
            }
        } else {
            alertMessage = "an_error_occurred_try_again".localized()
        }
        
        showingAlert = true
    }
}

extension RegistrationView: AuthenticationFormProtocol {
    var formIsValid: Bool {
        !email.isEmpty
        && email.contains("@")
        && !password.isEmpty
        && password.count > 5
        && !fullName.isEmpty
        && password == confirmPassword
    }
}

struct RegistrationView_Previews: PreviewProvider {
    static var previews: some View {
        RegistrationView()
    }
}
