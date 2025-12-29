//
//  SwiftUIView.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-02-09.
//

import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @State private var email: String
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var showCreateAccountAlert = false
    @State private var showResetPasswordAlert = false
    @State private var showResetConfirmation = false
    @State private var navigateToMain = false
    @State private var isLoggingIn = false
    @EnvironmentObject var viewModel: AuthViewModel
    
    // Validation states
    @State private var emailValidationMessage: String?
    
    // Constants to simplify complex expressions
    private let mainColor = Color(red: 68/255, green: 55/255, blue: 235/255)
    
    init(email: String = "") {
        _email = State(initialValue: email)
    }
    
    // Computed properties to break down complex expressions
    private var isFormValid: Bool {
        return !email.isEmpty && email.contains("@") && !password.isEmpty && password.count > 5
    }
    
    private var shouldShowButton: Bool {
        return isFormValid && !isLoggingIn && !viewModel.isLoading
    }
    
    private var buttonOpacity: Double {
        return shouldShowButton ? 1.0 : 0.5
    }
    
    private var isButtonDisabled: Bool {
        return !isFormValid || isLoggingIn || viewModel.isLoading
    }
    
    private var isInputDisabled: Bool {
        return isLoggingIn || viewModel.isLoading
    }
    
    var body: some View {
        NavigationStack {
            VStack {                
                logoSection
                inputFieldsSection
                errorMessageSection
                forgotPasswordSection
                signInButtonSection
                Spacer()
                signUpSection
            }
            .navigationDestination(isPresented: $navigateToMain) {
                MainTabView()
                    .navigationBarBackButtonHidden()
            }
            .alert("account_not_found".localized(), isPresented: $showCreateAccountAlert) {
                Button(LocalizedStringKey.cancel.localized(), role: .cancel) { }
                NavigationLink("create_account".localized()) {
                    RegistrationView()
                        .navigationBarBackButtonHidden(true)
                }
            } message: {
                Text("\(LocalizedStringKey.wouldYouLikeToCreate.localized()) \(email)?")
            }
            .alert("reset_password".localized(), isPresented: $showResetPasswordAlert) {
                Button(LocalizedStringKey.cancel.localized(), role: .cancel) { }
                Button(LocalizedStringKey.reset.localized()) {
                    handlePasswordReset()
                }
            } message: {
                Text("\(LocalizedStringKey.sendPasswordResetEmail.localized()) \(email)?")
            }
            .alert("password_reset_email_sent".localized(), isPresented: $showResetConfirmation) {
                Button(LocalizedStringKey.ok.localized(), role: .cancel) { }
            } message: {
                Text(LocalizedStringKey.checkYourEmail.localized())
            }
        }
        .onChange(of: viewModel.networkAvailable) {
            if !viewModel.networkAvailable {
                errorMessage = "no_internet_connection".localized()
            } else {
                // If network becomes available again, clear the error message
                if errorMessage == "no_internet_connection".localized() {
                    errorMessage = nil
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var logoSection: some View {
        Image("HauteVision")
            .resizable()
            .scaledToFit()
            .frame(width: 140, height: 140)
            .padding(.vertical, 24)
    }
    
    private var inputFieldsSection: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 4) {
                InputView(text: $email, 
                        title: "email_address".localized(), 
                        placeholder: "email_address_placeholder".localized())
                    .autocapitalization(.none)
                    .textInputAutocapitalization(.never)
                    .disabled(isInputDisabled)
                    .onChange(of: email) { _, newValue in
                        validateEmail(newValue)
                        // Clear error when user starts typing
                        if errorMessage != nil {
                            errorMessage = nil
                        }
                    }
                
                if let message = emailValidationMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundColor(message.contains("valid") ? mainColor : .red)
                }
            }
            
            InputView(text: $password, 
                    title: "password_title".localized(), 
                    placeholder: "enter_your_password".localized(), 
                    isSecureField: true)
                .disabled(isInputDisabled)
                .onChange(of: password) { _, _ in
                    // Clear error when user starts typing
                    if errorMessage != nil {
                        errorMessage = nil
                    }
                }
        }
        .padding(.horizontal)
        .padding(.top, 12)
    }
    
    private var errorMessageSection: some View {
        Group {
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding(.top, 8)
                    .padding(.horizontal)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    private var forgotPasswordSection: some View {
        Button {
            if email.isEmpty || !email.contains("@") {
                errorMessage = "enter_valid_email_to_reset_password".localized()
            } else {
                showResetPasswordAlert = true
            }
        } label: {
            Text(LocalizedStringKey.forgotPassword.localized())
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundColor(mainColor)
                .padding(.top, 8)
                .padding(.trailing, 28)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .disabled(isInputDisabled)
    }
    
    private var signInButtonSection: some View {
        Button(action: {
            handleSignIn()
        }) {
            HStack {
                if isLoggingIn || viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(LocalizedStringKey.signIn.localized())
                        .fontWeight(.semibold)
                    Image(systemName: "arrow.right")
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(mainColor)
            .cornerRadius(10)
        }
        .disabled(isButtonDisabled)
        .opacity(buttonOpacity)
        .padding(.horizontal, 16)
        .padding(.top, 24)
    }
    
    private var signUpSection: some View {
        NavigationLink {
            RegistrationView()
                .navigationBarBackButtonHidden()
        } label: {
            HStack(spacing: 3) {
                Text(LocalizedStringKey.dontHaveAccount.localized())
                    .foregroundColor(.secondary)
                Text(LocalizedStringKey.signUp.localized())
                    .fontWeight(.bold)
                    .foregroundColor(mainColor)
            }
            .font(.system(size: 14))
        }
        .disabled(isInputDisabled)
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
    
    private func handleSignIn() {
        guard !isLoggingIn else { 
            return 
        }
        
        if !viewModel.networkAvailable {
            errorMessage = "no_internet_connection".localized()
            return
        }
        
        isLoggingIn = true
        errorMessage = nil
        
        Task {
            do {
                try await viewModel.signIn(withEmail: email, password: password)
                await MainActor.run {
                    navigateToMain = true
                }
            } catch {
                handleSignInError(error)
            }
            await MainActor.run {
                isLoggingIn = false
            }
        }
    }
    
    private func handleSignInError(_ error: Error) {
        let nsError = error as NSError
        
        // Handle Firebase Auth errors
        if nsError.domain == AuthErrorDomain {
            switch nsError.code {
            case AuthErrorCode.wrongPassword.rawValue:
                errorMessage = "incorrect_password_check_again".localized()
            case AuthErrorCode.userNotFound.rawValue:
                showCreateAccountAlert = true
                return
            case AuthErrorCode.userDisabled.rawValue:
                errorMessage = "account_disabled_contact_support".localized()
            case AuthErrorCode.invalidEmail.rawValue:
                errorMessage = "invalid_email_format_enter_valid".localized()
            case AuthErrorCode.tooManyRequests.rawValue:
                errorMessage = "too_many_failed_attempts".localized()
            default:
                errorMessage = "sign_in_failed_check_credentials".localized()
            }
        }
        // Handle network error
        else if nsError.domain == "AuthError" && nsError.code == -1 {
            errorMessage = "network_error_check_connection".localized()
        }
        // Handle other errors
        else {
            errorMessage = "unable_to_sign_in_try_later".localized()
        }
    }
    
    private func handlePasswordReset() {
        Task {
            do {
                try await viewModel.resetPassword(email: email)
                showResetConfirmation = true
            } catch {
                let nsError = error as NSError
                
                if nsError.domain == AuthErrorDomain && nsError.code == AuthErrorCode.userNotFound.rawValue {
                    errorMessage = "no_account_found_email".localized()
                } else if nsError.domain == "AuthError" && nsError.code == -1 {
                    errorMessage = "network_error_check_connection".localized()
                } else {
                    errorMessage = "failed_to_send_reset_email".localized()
                }
            }
        }
    }
}

extension LoginView: AuthenticationFormProtocol {
    var formIsValid: Bool {
        return isFormValid
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View{
        LoginView()
            .environmentObject(AuthViewModel())
    }
}
