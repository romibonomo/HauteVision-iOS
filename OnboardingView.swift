//
//  OnboardingView.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-03-09.
//

import SwiftUI

struct OnboardingPage {
    let title: String
    let subtitle: String
    let imageName: String
    let description: String
}

struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var currentPage = 0
    @State private var showPrivacyPolicy = false
    @State private var hasAcceptedPrivacyPolicy = false
    
    private let onboardingPages = [
        OnboardingPage(
            title: "Welcome to HauteVision",
            subtitle: "Your Personal Eye Health Companion",
            imageName: "eye",
            description: "Track your eye health journey with personalized care and comprehensive monitoring."
        ),
        OnboardingPage(
            title: "Track Multiple Conditions",
            subtitle: "Comprehensive Eye Health Monitoring",
            imageName: "list.bullet.clipboard",
            description: "Monitor glaucoma, dry eye, keratoconus, corneal transplants, and more in one place."
        ),
        OnboardingPage(
            title: "Smart Reminders",
            subtitle: "Never Miss Your Medications",
            imageName: "bell.badge",
            description: "Set custom reminders for medications and appointments to stay on top of your treatment."
        ),
        OnboardingPage(
            title: "Data Visualization",
            subtitle: "See Your Progress",
            imageName: "chart.line.uptrend.xyaxis",
            description: "Visualize your eye health data with interactive charts and trends over time."
        ),
        OnboardingPage(
            title: "Privacy & Security",
            subtitle: "Your Data is Protected",
            imageName: "lock.shield",
            description: "Your health information is encrypted and secure. We prioritize your privacy above all else."
        )
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.98, green: 0.98, blue: 0.99), // FAF9FD
                    Color(red: 0.91, green: 0.87, blue: 0.96)  // E8DEF5
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        OnboardingPageView(page: onboardingPages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Navigation controls
                VStack(spacing: 20) {
                    // Get Started button only on last page (above pagination)
                    if currentPage == onboardingPages.count - 1 {
                        Button("Get Started") {
                            if hasAcceptedPrivacyPolicy {
                                // Complete onboarding and go to login
                                viewModel.completeOnboarding()
                                showOnboarding = false
                            } else {
                                // Show privacy policy on last page
                                showPrivacyPolicy = true
                            }
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            hasAcceptedPrivacyPolicy
                            ? Color(red: 0.27, green: 0.22, blue: 0.92)
                            : Color.gray.opacity(0.5)
                        )
                        .cornerRadius(25)
                        .padding(.horizontal, 30)
                        .padding(.top, 20)
                    }
                    
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<onboardingPages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color(red: 0.27, green: 0.22, blue: 0.92) : Color.gray.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut, value: currentPage)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Navigation buttons
                    HStack {
                        // Back button
                        if currentPage > 0 {
                            Button("Back") {
                                withAnimation {
                                    currentPage -= 1
                                }
                            }
                            .foregroundColor(Color(red: 0.27, green: 0.22, blue: 0.92))
                            .font(.system(size: 16, weight: .medium))
                        }
                        
                        Spacer()
                        
                        // Next button (replaces Skip)
                        if currentPage < onboardingPages.count - 1 {
                            Button("Next") {
                                withAnimation {
                                    currentPage += 1
                                }
                            }
                            .foregroundColor(Color(red: 0.27, green: 0.22, blue: 0.92))
                            .font(.system(size: 16, weight: .medium))
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showPrivacyPolicy) {
            OnboardingPrivacyPolicyView(hasAccepted: $hasAcceptedPrivacyPolicy, showOnboarding: $showOnboarding)
        }
        .onChange(of: hasAcceptedPrivacyPolicy) {
            if hasAcceptedPrivacyPolicy {
                viewModel.completeOnboarding()
                showOnboarding = false
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: page.imageName)
                .font(.system(size: 80))
                .foregroundColor(Color(red: 0.27, green: 0.22, blue: 0.92))
                .frame(height: 120)
            
            // Text content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.27, green: 0.22, blue: 0.92))
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
        .padding(.horizontal, 30)
    }
}

struct OnboardingPrivacyPolicyView: View {
    @Binding var hasAccepted: Bool
    @Binding var showOnboarding: Bool
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Privacy Policy")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Last updated: March 2025")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        PrivacySection(
                            title: "Information We Collect",
                            content: "We collect health-related information you provide, including eye health data, medication schedules, and appointment information. This data is used solely to provide you with personalized care and monitoring services."
                        )
                        
                        PrivacySection(
                            title: "How We Use Your Information",
                            content: "Your health information is used to provide personalized care recommendations, medication reminders, and progress tracking. We do not sell or share your personal health information with third parties."
                        )
                        
                        PrivacySection(
                            title: "Data Security",
                            content: "We implement industry-standard security measures to protect your health information. All data is encrypted in transit and at rest, and we regularly review our security practices."
                        )
                        
                        PrivacySection(
                            title: "Your Rights",
                            content: "You have the right to access, modify, or delete your personal information at any time. You can also opt out of certain data collection practices through the app settings."
                        )
                        
                        PrivacySection(
                            title: "Contact Us",
                            content: "If you have questions about this privacy policy or our data practices, please contact us at privacy@hautevision.com"
                        )
                    }
                }
                .padding(20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Back") {
                    dismiss()
                },
                trailing: Button("Accept") {
                    hasAccepted = true
                    dismiss()
                }
                .disabled(hasAccepted)
            )
        }
        .onChange(of: hasAccepted) {
            if hasAccepted {
                // Complete onboarding
                viewModel.completeOnboarding()
            }
        }
    }
}

struct PrivacySection: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
            
            Text(content)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.gray)
                .lineLimit(nil)
        }
    }
}

#Preview {
    OnboardingView(showOnboarding: .constant(true))
        .environmentObject(AuthViewModel())
}
