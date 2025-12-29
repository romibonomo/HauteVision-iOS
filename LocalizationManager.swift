//
//  LocalizationManager.swift
//  HauteVision
//
//  Created by AI Assistant on 2025-01-27.
//

import SwiftUI
import Foundation

// MARK: - Language Enum
enum Language: String, CaseIterable {
    case english = "en"
    case french = "fr"
    
    var displayName: String {
        switch self {
        case .english:
            return "English"
        case .french:
            return "Français"
        }
    }
    
    var flag: String {
        switch self {
        case .english:
            return "🇺🇸"
        case .french:
            return "🇫🇷"
        }
    }
}

// MARK: - Localization Manager
class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()
    
    @Published var currentLanguage: Language {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "selectedLanguage")
            // Post notification for language change
            NotificationCenter.default.post(name: .languageChanged, object: nil)
        }
    }
    
    private init() {
        // Load saved language or default to English
        let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
        self.currentLanguage = Language(rawValue: savedLanguage) ?? .english
    }
    
    func setLanguage(_ language: Language) {
        currentLanguage = language
    }
    
    func toggleLanguage() {
        currentLanguage = currentLanguage == .english ? .french : .english
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}

// MARK: - Localized String Keys
struct LocalizedStringKey {
    // MARK: - Common
    static let home = "home"
    static let profile = "profile"
    static let about = "about"
    static let settings = "settings"
    static let language = "language"
    static let english = "english"
    static let french = "french"
    static let save = "save"
    static let cancel = "cancel"
    static let edit = "edit"
    static let delete = "delete"
    static let confirm = "confirm"
    static let ok = "ok"
    static let error = "error"
    static let success = "success"
    
    // MARK: - Profile
    static let accountSettings = "account_settings"
    static let changePassword = "change_password"
    static let signOut = "sign_out"
    static let deleteAccount = "delete_account"
    static let resetOnboarding = "reset_onboarding"
    static let privacyPolicy = "privacy_policy"
    static let currentPassword = "current_password"
    static let newPassword = "new_password"
    static let confirmNewPassword = "confirm_new_password"
    static let passwordChanged = "password_changed"
    static let passwordChangedMessage = "password_changed_message"
    static let deleteAccountConfirmation = "delete_account_confirmation"
    static let deleteAccountMessage = "delete_account_message"
    
    // MARK: - About Us
    static let aboutUs = "about_us"
    static let visionaryApproach = "visionary_approach"
    static let ourMission = "our_mission"
    static let ourVision = "our_vision"
    static let ourCoreValues = "our_core_values"
    static let ourExpertise = "our_expertise"
    static let contactUs = "contact_us"
    static let openingHours = "opening_hours"
    static let saturdayToSunday = "saturday_to_sunday"
    static let mondayToFriday = "monday_to_friday"
    static let closed = "closed"
    static let visitOurWebsite = "visit_our_website"
    static let trustYourVision = "trust_your_vision"
    
    // MARK: - Values
    static let innovation = "innovation"
    static let integrity = "integrity"
    static let excellence = "excellence"
    static let collaboration = "collaboration"
    static let compassion = "compassion"
    
    // MARK: - Home
    static let welcomeToHauteVision = "welcome_to_haute_vision"
    static let hello = "hello"
    
    // MARK: - My Health
    static let myHealth = "my_health"
    static let eyeConditions = "eye_conditions"
    static let cornealHealth = "corneal_health"
    static let glaucoma = "glaucoma"
    static let retinalInjections = "retinal_injections"
    static let dryEye = "dry_eye"
    static let fuchsDystrophy = "fuchs_dystrophy"
    static let cornealTransplant = "corneal_transplant"
    static let keratoconus = "keratoconus"
    static let comingSoon = "coming_soon"
    static let underDevelopment = "under_development"
    
    // MARK: - Privacy Policy
    static let privacyPolicyTitle = "privacy_policy_title"
    static let lastUpdated = "last_updated"
    static let welcomeToHauteVisionApp = "welcome_to_haute_vision_app"
    static let privacyPolicyIntro = "privacy_policy_intro"
    static let informationWeCollect = "information_we_collect"
    static let informationWeCollectDesc = "information_we_collect_desc"
    static let personalInformationWeCollect = "personal_information_we_collect"
    static let automaticallyCollectedInformation = "automatically_collected_information"
    static let automaticallyCollectedInformationDesc = "automatically_collected_information_desc"
    static let howWeUseYourInformation = "how_we_use_your_information"
    static let howWeUseYourInformationDesc = "how_we_use_your_information_desc"
    static let sharingYourInformation = "sharing_your_information"
    static let sharingYourInformationDesc = "sharing_your_information_desc"
    static let dataSecurity = "data_security"
    static let dataSecurityDesc = "data_security_desc"
    static let yourRights = "your_rights"
    static let yourRightsDesc = "your_rights_desc"
    static let cookiesAndTracking = "cookies_and_tracking"
    static let cookiesAndTrackingDesc = "cookies_and_tracking_desc"
    static let thirdPartyLinks = "third_party_links"
    static let thirdPartyLinksDesc = "third_party_links_desc"
    static let contactUsPrivacy = "contact_us_privacy"
    static let contactUsPrivacyDesc = "contact_us_privacy_desc"
    static let changesToPrivacyPolicy = "changes_to_privacy_policy"
    static let changesToPrivacyPolicyDesc = "changes_to_privacy_policy_desc"
    static let consentToPrivacyPolicy = "consent_to_privacy_policy"
    static let thankYouForTrusting = "thank_you_for_trusting"
    
    // MARK: - Edit Profile
    static let editProfile = "edit_profile"
    static let fullName = "full_name"
    static let emailAddress = "email_address"
    static let enterYourName = "enter_your_name"
    static let change = "change"
    static let profileUpdatedSuccessfully = "profile_updated_successfully"
    static let changeEmail = "change_email"
    static let currentEmail = "current_email"
    static let newEmail = "new_email"
    static let sendVerificationEmail = "send_verification_email"
    static let verificationEmailSent = "verification_email_sent"
    static let verificationEmailSentMessage = "verification_email_sent_message"
    static let updatePassword = "update_password"
    static let passwordUpdatedSuccessfully = "password_updated_successfully"
}

// MARK: - Localized Strings
struct LocalizedStrings {
    private static let strings: [Language: [String: String]] = [
        .english: [
            // Common
            "home": "Home",
            "profile": "Profile",
            "about": "About",
            "settings": "Settings",
            "language": "Language",
            "english": "English",
            "french": "Français",
            "save": "Save",
            "cancel": "Cancel",
            "edit": "Edit",
            "delete": "Delete",
            "confirm": "Confirm",
            "ok": "OK",
            "error": "Error",
            "success": "Success",
            
            // Profile
            "account_settings": "Account Settings",
            "change_password": "Change Password",
            "sign_out": "Sign Out",
            "delete_account": "Delete Account",
            "reset_onboarding": "Reset Onboarding",
            "privacy_policy": "Privacy Policy",
            "current_password": "Current Password",
            "new_password": "New Password",
            "confirm_new_password": "Confirm New Password",
            "password_changed": "Password Changed",
            "password_changed_message": "Your password has been successfully changed.",
            "delete_account_confirmation": "Delete Account",
            "delete_account_message": "Are you sure you want to delete your account? This action cannot be undone.",
            
            // About Us
            "about_us": "About Us",
            "visionary_approach": "A visionary approach to care",
            "our_mission": "Our Mission",
            "our_vision": "Our Vision",
            "our_core_values": "Our Core Values",
            "our_expertise": "Our Expertise",
            "contact_us": "Contact Us",
            "opening_hours": "Opening Hours",
            "saturday_to_sunday": "Saturday to Sunday",
            "monday_to_friday": "Monday to Friday",
            "closed": "Closed",
            "visit_our_website": "Visit our website",
            "trust_your_vision": "Trust your vision to a higher level of care.",
            
            // Values
            "innovation": "Innovation",
            "integrity": "Integrity",
            "excellence": "Excellence",
            "collaboration": "Collaboration",
            "compassion": "Compassion",
            
            // Home
            "welcome_to_haute_vision": "Welcome to Haute Vision!",
            "hello": "Hello",
            
            // My Health
            "my_health": "My Health",
            "eye_conditions": "Eye Conditions",
            "corneal_health": "Corneal Health",
            "glaucoma": "Glaucoma",
            "retinal_injections": "Retinal Injections",
            "dry_eye": "Dry Eye",
            "fuchs_dystrophy": "Fuchs' Dystrophy",
            "corneal_transplant": "Corneal Transplant",
            "keratoconus": "Keratoconus",
            "coming_soon": "Coming Soon",
            "under_development": "This feature is under development and will be available in a future update.",
            "on_site_parking": "On-site parking available (1 hour free)",
            
            // Privacy Policy
            "privacy_policy_title": "Privacy Policy",
            "last_updated": "Last updated: 2025-03-03",
            "welcome_to_haute_vision_app": "Welcome to the Haute Vision Ophthalmology Clinic iOS App",
            "privacy_policy_intro": "Your privacy is important to us. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you visit our website www.hautevision.com. Please read this policy carefully. If you do not agree with the terms of this Privacy Policy, please do not access the site or proceed with the iOS App.",
            "information_we_collect": "Information We Collect",
            "information_we_collect_desc": "We may collect personal information that you provide directly to us when you: fill out a contact form, communicate with us via email or other means, or participate in certain activities on our website.",
            "personal_information_we_collect": "The personal information we collect may include: Full name; Email address; Phone number; Medical information relevant to your inquiry.",
            "automatically_collected_information": "Automatically Collected Information",
            "automatically_collected_information_desc": "When you visit our website, we may also collect certain information automatically, such as: IP address; Browser type; Pages visited and time spent on our site; Referring website.",
            "how_we_use_your_information": "How We Use Your Information",
            "how_we_use_your_information_desc": "We use the information we collect for various purposes, including to: schedule and confirm appointments; respond to your inquiries; improve our website and services; send you promotional materials, if you have opted in; and comply with legal obligations.",
            "sharing_your_information": "Sharing Your Information",
            "sharing_your_information_desc": "We do not sell or rent your personal information to third parties. However, we may share your information with service providers who help us operate our website and manage appointments, and with legal authorities if required by law.",
            "data_security": "Data Security",
            "data_security_desc": "We implement appropriate technical and organizational measures to protect your personal data from unauthorized access, disclosure, alteration, and destruction.",
            "your_rights": "Your Rights",
            "your_rights_desc": "You have the right to access, correct, and withdraw your personal data from our service. You may also request the deletion of your data, subject to legal requirements. If you wish to exercise any of these rights, please contact us at admin@hautevision.com.",
            "cookies_and_tracking": "Cookies and Tracking Technologies",
            "cookies_and_tracking_desc": "Our website may use cookies and similar tracking technologies to enhance your browsing experience. You can set your browser to refuse cookies or alert you when cookies are being sent.",
            "third_party_links": "Third-Party Links",
            "third_party_links_desc": "Our website may contain links to third-party websites. We are not responsible for the privacy practices of these websites.",
            "contact_us_privacy": "Contact Us",
            "contact_us_privacy_desc": "If you have any questions about this Privacy Policy, please contact us at:",
            "changes_to_privacy_policy": "Changes to This Privacy Policy",
            "changes_to_privacy_policy_desc": "We may update this Privacy Policy from time to time. The updated version will be indicated by an updated \"Last updated\" date and will be effective as soon as it is accessible.",
            "consent_to_privacy_policy": "By using our website, you consent to the terms of this Privacy Policy.",
            "thank_you_for_trusting": "Thank you for trusting Haute Vision Ophthalmology Clinic with your personal information",
            
            // Edit Profile
            "edit_profile": "Edit Profile",
            "full_name": "Full Name",
            "email_address": "Email Address",
            "enter_your_name": "Enter your name",
            "change": "Change",
            "change_password": "Change Password",
            "cancel": "Cancel",
            "save": "Save",
            "error": "Error",
            "success": "Success",
            "ok": "OK",
            "profile_updated_successfully": "Your profile has been updated successfully.",
            "change_email": "Change Email",
            "current_email": "Current Email",
            "new_email": "New Email",
            "current_password": "Current Password",
            "send_verification_email": "Send Verification Email",
            "verification_email_sent": "Verification Email Sent",
            "verification_email_sent_message": "A verification email has been sent to {email}. Please check your email and follow the instructions to complete the email change.",
            "update_password": "Update Password",
            "confirm_new_password": "Confirm New Password",
            "password_updated_successfully": "Your password has been successfully changed.",
            
            // About Us Content
            "mission_text": "To deliver unparalleled ophthalmological care that combines technical precision with a compassionate, patient-centred philosophy.",
            "vision_text": "To set a new standard in eye health by becoming a leader in innovation, education, and personalized treatment for patients across Canada and beyond.",
            "expertise_text": "Our team of ophthalmologists and surgeons bring decades of experience, treating thousands of patients with precision and care. We offer a full range of treatments for dry eyes, corneal and retinal diseases, cataracts, glaucoma, and eyelid disorders.",
            "innovation_description": "We embrace cutting-edge advancements in ophthalmology, ensuring our patients benefit from the most effective and state-of-the-art treatments available.",
            "integrity_description": "Our practice is built on transparency and ethical care, fostering trust and confidence.",
            "excellence_description": "We are committed to delivering the highest standard of care, combining technical expertise with a compassionate, patient-centred approach.",
            "collaboration_description": "Through teamwork and interdisciplinary communication, we provide holistic care tailored to the unique needs of each patient.",
            "compassion_description": "We prioritize patient well-being by creating a supportive, welcoming environment that places comfort and understanding at the forefront of every experience.",
        ],
        .french: [
            // Common
            "home": "Accueil",
            "profile": "Profil",
            "about": "À propos",
            "settings": "Paramètres",
            "language": "Langue",
            "english": "English",
            "french": "Français",
            "save": "Enregistrer",
            "cancel": "Annuler",
            "edit": "Modifier",
            "delete": "Supprimer",
            "confirm": "Confirmer",
            "ok": "OK",
            "error": "Erreur",
            "success": "Succès",
            
            // Profile
            "account_settings": "Paramètres du compte",
            "change_password": "Changer le mot de passe",
            "sign_out": "Se déconnecter",
            "delete_account": "Supprimer le compte",
            "reset_onboarding": "Réinitialiser l'introduction",
            "privacy_policy": "Politique de confidentialité",
            "current_password": "Mot de passe actuel",
            "new_password": "Nouveau mot de passe",
            "confirm_new_password": "Confirmer le nouveau mot de passe",
            "password_changed": "Mot de passe modifié",
            "password_changed_message": "Votre mot de passe a été modifié avec succès.",
            "delete_account_confirmation": "Supprimer le compte",
            "delete_account_message": "Êtes-vous sûr de vouloir supprimer votre compte ? Cette action ne peut pas être annulée.",
            
            // About Us
            "about_us": "À propos de nous",
            "visionary_approach": "Une approche visionnaire des soins",
            "our_mission": "Notre mission",
            "our_vision": "Notre vision",
            "our_core_values": "Nos valeurs fondamentales",
            "our_expertise": "Notre expertise",
            "contact_us": "Nous contacter",
            "opening_hours": "Heures d'ouverture",
            "saturday_to_sunday": "Samedi au dimanche",
            "monday_to_friday": "Lundi au vendredi",
            "closed": "Fermé",
            "visit_our_website": "Visitez notre site web",
            "trust_your_vision": "Confiez votre vision à un niveau de soins supérieur.",
            
            // Values
            "innovation": "Innovation",
            "integrity": "Intégrité",
            "excellence": "Excellence",
            "collaboration": "Collaboration",
            "compassion": "Compassion",
            
            // Home
            "welcome_to_haute_vision": "Bienvenue chez Haute Vision !",
            "hello": "Bonjour",
            
            // My Health
            "my_health": "Ma Santé",
            "eye_conditions": "Affections Oculaires",
            "corneal_health": "Santé Cornéenne",
            "glaucoma": "Glaucome",
            "retinal_injections": "Injections Rétiniennes",
            "dry_eye": "Œil Sec",
            "fuchs_dystrophy": "Dystrophie de Fuchs",
            "corneal_transplant": "Greffe de Cornée",
            "keratoconus": "Kératocône",
            "coming_soon": "Bientôt Disponible",
            "under_development": "Cette fonctionnalité est en cours de développement et sera disponible dans une future mise à jour.",
            "on_site_parking": "Stationnement sur place disponible (1 heure gratuite)",
            
            // Privacy Policy
            "privacy_policy_title": "Politique de Confidentialité",
            "last_updated": "Dernière mise à jour : 2025-03-03",
            "welcome_to_haute_vision_app": "Bienvenue dans l'application iOS de la Clinique d'Ophtalmologie Haute Vision",
            "privacy_policy_intro": "Votre confidentialité est importante pour nous. Cette Politique de Confidentialité explique comment nous collectons, utilisons, divulguons et protégeons vos informations lorsque vous visitez notre site web www.hautevision.com. Veuillez lire cette politique attentivement. Si vous n'êtes pas d'accord avec les termes de cette Politique de Confidentialité, veuillez ne pas accéder au site ou procéder avec l'application iOS.",
            "information_we_collect": "Informations que Nous Collectons",
            "information_we_collect_desc": "Nous pouvons collecter des informations personnelles que vous nous fournissez directement lorsque vous : remplissez un formulaire de contact, communiquez avec nous par e-mail ou d'autres moyens, ou participez à certaines activités sur notre site web.",
            "personal_information_we_collect": "Les informations personnelles que nous collectons peuvent inclure : Nom complet ; Adresse e-mail ; Numéro de téléphone ; Informations médicales pertinentes à votre demande.",
            "automatically_collected_information": "Informations Collectées Automatiquement",
            "automatically_collected_information_desc": "Lorsque vous visitez notre site web, nous pouvons également collecter certaines informations automatiquement, telles que : Adresse IP ; Type de navigateur ; Pages visitées et temps passé sur notre site ; Site web de référence.",
            "how_we_use_your_information": "Comment Nous Utilisons Vos Informations",
            "how_we_use_your_information_desc": "Nous utilisons les informations que nous collectons à diverses fins, notamment pour : planifier et confirmer les rendez-vous ; répondre à vos demandes ; améliorer notre site web et nos services ; vous envoyer du matériel promotionnel, si vous avez opté pour cela ; et respecter les obligations légales.",
            "sharing_your_information": "Partage de Vos Informations",
            "sharing_your_information_desc": "Nous ne vendons ni ne louons vos informations personnelles à des tiers. Cependant, nous pouvons partager vos informations avec des prestataires de services qui nous aident à exploiter notre site web et à gérer les rendez-vous, et avec les autorités légales si la loi l'exige.",
            "data_security": "Sécurité des Données",
            "data_security_desc": "Nous mettons en œuvre des mesures techniques et organisationnelles appropriées pour protéger vos données personnelles contre l'accès non autorisé, la divulgation, l'altération et la destruction.",
            "your_rights": "Vos Droits",
            "your_rights_desc": "Vous avez le droit d'accéder, de corriger et de retirer vos données personnelles de notre service. Vous pouvez également demander la suppression de vos données, sous réserve des exigences légales. Si vous souhaitez exercer l'un de ces droits, veuillez nous contacter à admin@hautevision.com.",
            "cookies_and_tracking": "Cookies et Technologies de Suivi",
            "cookies_and_tracking_desc": "Notre site web peut utiliser des cookies et des technologies de suivi similaires pour améliorer votre expérience de navigation. Vous pouvez configurer votre navigateur pour refuser les cookies ou vous alerter lorsque des cookies sont envoyés.",
            "third_party_links": "Liens Tiers",
            "third_party_links_desc": "Notre site web peut contenir des liens vers des sites web tiers. Nous ne sommes pas responsables des pratiques de confidentialité de ces sites web.",
            "contact_us_privacy": "Nous Contacter",
            "contact_us_privacy_desc": "Si vous avez des questions concernant cette Politique de Confidentialité, veuillez nous contacter à :",
            "changes_to_privacy_policy": "Modifications de Cette Politique de Confidentialité",
            "changes_to_privacy_policy_desc": "Nous pouvons mettre à jour cette Politique de Confidentialité de temps à autre. La version mise à jour sera indiquée par une date \"Dernière mise à jour\" mise à jour et sera effective dès qu'elle sera accessible.",
            "consent_to_privacy_policy": "En utilisant notre site web, vous consentez aux termes de cette Politique de Confidentialité.",
            "thank_you_for_trusting": "Merci de faire confiance à la Clinique d'Ophtalmologie Haute Vision avec vos informations personnelles",
            
            // Edit Profile
            "edit_profile": "Modifier le Profil",
            "full_name": "Nom Complet",
            "email_address": "Adresse E-mail",
            "enter_your_name": "Entrez votre nom",
            "change": "Modifier",
            "change_password": "Changer le Mot de Passe",
            "cancel": "Annuler",
            "save": "Enregistrer",
            "error": "Erreur",
            "success": "Succès",
            "ok": "OK",
            "profile_updated_successfully": "Votre profil a été mis à jour avec succès.",
            "change_email": "Changer l'E-mail",
            "current_email": "E-mail Actuel",
            "new_email": "Nouvel E-mail",
            "current_password": "Mot de Passe Actuel",
            "send_verification_email": "Envoyer l'E-mail de Vérification",
            "verification_email_sent": "E-mail de Vérification Envoyé",
            "verification_email_sent_message": "Un e-mail de vérification a été envoyé à {email}. Veuillez vérifier votre e-mail et suivre les instructions pour terminer le changement d'e-mail.",
            "update_password": "Mettre à Jour le Mot de Passe",
            "confirm_new_password": "Confirmer le Nouveau Mot de Passe",
            "password_updated_successfully": "Votre mot de passe a été modifié avec succès.",
            
            // About Us Content
            "mission_text": "Offrir des soins ophtalmologiques inégalés qui allient précision technique et philosophie de soins compatissante centrée sur le patient.",
            "vision_text": "Établir une nouvelle norme en santé oculaire en devenant un leader en innovation, éducation et traitement personnalisé pour les patients à travers le Canada et au-delà.",
            "expertise_text": "Notre équipe d'ophtalmologistes et de chirurgiens apporte des décennies d'expérience, traitant des milliers de patients avec précision et soin. Nous offrons une gamme complète de traitements pour les yeux secs, les maladies cornéennes et rétiniennes, les cataractes, le glaucome et les troubles des paupières.",
            "innovation_description": "Nous adoptons les avancées de pointe en ophtalmologie, garantissant que nos patients bénéficient des traitements les plus efficaces et les plus modernes disponibles.",
            "integrity_description": "Notre pratique est construite sur la transparence et les soins éthiques, favorisant la confiance et l'assurance.",
            "excellence_description": "Nous nous engageons à offrir le plus haut standard de soins, combinant expertise technique et approche compatissante centrée sur le patient.",
            "collaboration_description": "Grâce au travail d'équipe et à la communication interdisciplinaire, nous fournissons des soins holistiques adaptés aux besoins uniques de chaque patient.",
            "compassion_description": "Nous privilégions le bien-être du patient en créant un environnement de soutien et accueillant qui place le confort et la compréhension au premier plan de chaque expérience.",
        ]
    ]
    
    static func localizedString(for key: String, language: Language = LocalizationManager.shared.currentLanguage) -> String {
        return strings[language]?[key] ?? strings[.english]?[key] ?? key
    }
}

// MARK: - Localized Text View Modifier
struct LocalizedText: View {
    let key: String
    let language: Language
    
    init(_ key: String, language: Language? = nil) {
        self.key = key
        self.language = language ?? LocalizationManager.shared.currentLanguage
    }
    
    var body: some View {
        Text(LocalizedStrings.localizedString(for: key, language: language))
    }
}

// MARK: - Localized String Extension
extension String {
    func localized(language: Language? = nil) -> String {
        // Use the passed language or get it from the current LocalizationManager instance
        let currentLang = language ?? LocalizationManager.shared.currentLanguage
        return LocalizedStrings.localizedString(for: self, language: currentLang)
    }
    
    func localized() -> String {
        return LocalizedStrings.localizedString(for: self, language: LocalizationManager.shared.currentLanguage)
    }
}

