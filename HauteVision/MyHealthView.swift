import SwiftUI
import Foundation

struct MyHealthView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 32) {
                        // App Title
                        Text("Haute Vision")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.top, 16)
                            .foregroundColor(Color(.darkText))
                        
                        // Eye Conditions Section
                        VStack(spacing: 20) {
                            Text("Eye Conditions")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(Color(.darkGray))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            
                            // Corneal Health
                            NavigationLink(destination: CornealHealthView()) {
                                ConditionRow(iconName: "Cornea_icon", iconColor: .blue, title: "Corneal Health")
                            }
                            
                            // Keratoconus
                            NavigationLink(destination: KeratoconusView()) {
                                ConditionRow(iconName: "Glaucoma_icon", iconColor: .blue, title: "Keratoconus")
                            }
                            
                            // Retinal Injections
                            NavigationLink(destination: PlaceholderDetailView(title: "Retinal Injections")) {
                                ConditionRow(iconName: "Retina_icon", iconColor: .blue, title: "Retinal Injections")
                            }
                        }
                        
                        // About Us Section
                        VStack(spacing: 20) {
                            Text("About Us")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(Color(.darkGray))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            
                            NavigationLink(destination: PlaceholderDetailView(title: "About Us")) {
                                ConditionRow(iconName: "info.circle", iconColor: .blue, title: "About Us")
                            }
                        }
                        
                        Spacer(minLength: 100) // Add space for the privacy policy link
                    }
                    .padding(.vertical)
                }
                .background(Color.white)
                
                // Privacy Policy Link at bottom
                VStack {
                    Spacer()
                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        Text("Privacy Policy")
                            .font(.footnote)
                            .foregroundColor(.blue)
                    }
                    .padding(.bottom, 16)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// Condition Row View
struct ConditionRow: View {
    let iconName: String
    let iconColor: Color
    let title: String
    
    var body: some View {
        HStack(spacing: 16) {
            // Use Image for custom assets, fallback to SF Symbol if not found
            Group {
                if UIImage(named: iconName) != nil {
                    Image(iconName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundColor(iconColor)
                } else {
                    Image(systemName: iconName)
                        .font(.title3)
                        .foregroundColor(iconColor)
                }
            }
            .frame(width: 24, height: 24)
            .padding(12)
            .background(iconColor.opacity(0.1))
            .clipShape(Circle())
            
            Text(title)
                .font(.headline)
                .foregroundColor(Color(.darkText))
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundColor(Color(.systemGray3))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray5), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

// Placeholder Detail View
struct PlaceholderDetailView: View {
    let title: String
    let message: String = "Coming Soon"
    let description: String = "This feature is under development and will be available in a future update."
    
    var body: some View {
        VStack(spacing: 24) {
            // Use custom icon if available
            if let iconName = iconForTitle(title) {
                if UIImage(named: iconName) != nil {
                    Image(iconName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 100, height: 100)
                        .foregroundColor(.blue)
                        .padding(.top, 50)
                } else {
                    Image(systemName: "eye")
                        .font(.system(size: 70))
                        .foregroundColor(.blue)
                        .padding(.top, 50)
                }
            } else {
                Image(systemName: "eye")
                    .font(.system(size: 70))
                    .foregroundColor(.blue)
                    .padding(.top, 50)
            }
            
            Text(title)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color(.darkText))
            
            Text(message)
                .font(.title2)
                .foregroundColor(.gray)
            
            Text(description)
                .multilineTextAlignment(.center)
                .foregroundColor(Color(.darkGray))
                .padding(.horizontal, 40)
            
            Spacer()
        }
        .navigationTitle(title)
        .background(Color.white)
    }
    
    // Helper function to determine icon based on title
    private func iconForTitle(_ title: String) -> String? {
        switch title.lowercased() {
        case "corneal health": return "Cornea_icon"
        case "glaucoma": return "Glaucoma_icon"
        case "retinal injections": return "Retina_icon"
        case "about us": return "info.circle"
        default: return nil
        }
    }
}

// Corneal Health View
struct CornealHealthView: View {
    @State private var selectedCondition = CornealCondition.fuchs
    
    var body: some View {
        VStack(spacing: 0) {
            // Condition Selector
            ConditionPicker(selectedCondition: $selectedCondition)
                .padding(.horizontal)
                .padding(.top)
            
            // Divider
            Divider()
                .padding(.vertical, 8)
            
            // Content based on selected condition
            ScrollView {
                VStack(spacing: 20) {
                    switch selectedCondition {
                    case .fuchs:
                        FuchsDystrophyView()
                    case .transplant:
                        CornealTransplantView()
                    case .keratoconus:
                        ComingSoonView(
                            title: "Keratoconus",
                            message: "Monitor your keratoconus progression for both eyes (OD & OS) separately.",
                            iconName: "Cornea_icon"
                        )
                    case .dryEye:
                        ComingSoonView(
                            title: "Dry Eye",
                            message: "Track your dry eye symptoms and treatment effectiveness.",
                            iconName: "DryEye_icon"
                        )
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Corneal Health")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.white)
    }
}

// Corneal Condition Enum
enum CornealCondition: String, CaseIterable, Identifiable {
    case fuchs = "Fuchs' Dystrophy"
    case transplant = "Corneal Transplant"
    case keratoconus = "Keratoconus"
    case dryEye = "Dry Eye"
    
    var id: String { self.rawValue }
}

// Condition Picker View
struct ConditionPicker: View {
    @Binding var selectedCondition: CornealCondition
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(CornealCondition.allCases) { condition in
                    ConditionButton(
                        title: condition.rawValue,
                        isSelected: selectedCondition == condition
                    ) {
                        selectedCondition = condition
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// Condition Button
struct ConditionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .blue)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
                .cornerRadius(20)
        }
    }
}

// Coming Soon View
struct ComingSoonView: View {
    let title: String
    let message: String
    let iconName: String
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            if UIImage(named: iconName) != nil {
                Image(iconName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
            } else {
                Image(systemName: "eye")
                    .font(.system(size: 70))
                    .foregroundColor(.blue)
            }
            
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color(.darkText))
            
            Text("Coming Soon")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(Color(.darkGray))
                .padding(.horizontal, 40)
            
            Spacer()
        }
        .padding()
    }
}

struct MyHealthView_Previews: PreviewProvider {
    static var previews: some View {
        MyHealthView()
            .environmentObject(AuthViewModel())
    }
}
