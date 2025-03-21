//
//  ProfileView.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-02-10.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var showDeleteConfirmation = false
    @State private var navigateToLogin = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isDeleting = false
     
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    if let user = viewModel.currentUser {
                        VStack(spacing: 12) {
                            // Profile Picture with Initials
                            Text(user.initials)
                                .font(.title)
                                .fontWeight(.semibold)
                                .foregroundColor(.black)
                                .frame(width: 72, height: 72)
                                .background(Color(.systemGray5))
                                .clipShape(Circle())
                            
                            // User Info
                            VStack(spacing: 4) {
                                Text(user.name)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                
                                Text(user.email)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    // Account Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ACCOUNT")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                        
                        VStack(spacing: 1) {
                            // Sign Out Button
                            Button {
                                viewModel.signOut()
                                navigateToLogin = true
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.left.circle")
                                        .foregroundColor(.blue)
                                    Text("Sign Out")
                                        .foregroundColor(.black)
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
                                    Text("Delete Account")
                                        .foregroundColor(.black)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.white)
                            }
                        }
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                
                // Privacy Link at bottom
                VStack(spacing: 8) {
                    Divider()
                        .padding(.horizontal)
                    
                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        HStack {
                            Text("Privacy Policy")
                                .font(.footnote)
                                .foregroundColor(.blue)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote)
                                .foregroundColor(.blue)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 16)
            }
            .background(Color(.systemGray6))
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
            .navigationDestination(isPresented: $navigateToLogin) {
                LoginView()
                    .navigationBarBackButtonHidden()
            }
        }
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
