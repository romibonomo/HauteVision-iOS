//
//  LanguageSwitcherView.swift
//  HauteVision
//
//  Created by AI Assistant on 2025-01-27.
//

import SwiftUI

struct LanguageSwitcherView: View {
    @EnvironmentObject var localizationManager: LocalizationManager
    @State private var showingLanguagePicker = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Current Language Display
            VStack(spacing: 12) {
                Text(LocalizedStringKey.language.localized())
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                HStack(spacing: 16) {
                    Text(localizationManager.currentLanguage.flag)
                        .font(.system(size: 40))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(localizationManager.currentLanguage.displayName)
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Text(localizationManager.currentLanguage == .english ? "English" : "Français")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
                )
            }
            
            // Language Selection Buttons
            VStack(spacing: 12) {
                ForEach(Language.allCases, id: \.self) { language in
                    LanguageButton(
                        language: language,
                        isSelected: localizationManager.currentLanguage == language,
                        action: {
                            localizationManager.setLanguage(language)
                        }
                    )
                }
            }
            
            Spacer()
            
            // Info Text
            VStack(spacing: 8) {
                Text("Language preference will be saved and applied across the entire app.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Text("La préférence de langue sera sauvegardée et appliquée dans toute l'application.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)
        }
        .padding()
        .navigationTitle(LocalizedStringKey.settings.localized())
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LanguageButton: View {
    let language: Language
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(language.flag)
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(language.displayName)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(language == .english ? "English" : "Français")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(hex: "#4437EB"))
                        .font(.title3)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color(hex: "#4437EB").opacity(0.1) : Color(.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? Color(hex: "#4437EB") : Color(.systemGray6), lineWidth: isSelected ? 2 : 0.5)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
struct LanguageSwitcherView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            LanguageSwitcherView()
                .environmentObject(LocalizationManager.shared)
        }
    }
}
