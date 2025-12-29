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
        
        // Initialize translations from JSON files
        LocalizedStrings.loadTranslations()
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
    
    // MARK: - Common UI Elements
    static let time = "time"
    
    // MARK: - Dry Eye
    static let aboutDryEye = "about_dry_eye"
    static let trackDryEyeMeasurements = "track_dry_eye_measurements"
    static let followUsInstagram = "follow_us_instagram"
    static let followUs = "follow_us"
    static let addMeasurement = "add_measurement"
    static let measurementsOverTime = "measurements_over_time"
    static let osdiQuestionnaire = "osdi_questionnaire"
    static let symptomScore = "symptom_score"
    static let osmolarity = "osmolarity"
    static let tearFilmOsmolarity = "tear_film_osmolarity"
    static let meibography = "meibography"
    static let glandLossPercentage = "gland_loss_percentage"
    static let tearMeniscusHeight = "tear_meniscus_height"
    static let tmhMeasurement = "tmh_measurement"
    static let measurementHistory = "measurement_history"
    static let noMeasurements = "no_measurements"
    static let addFirstMeasurement = "add_first_measurement"
    static let startTracking = "start_tracking"
    static let noData = "no_data"
    static let addFirstMeasurementToStart = "add_first_measurement_to_start"
    static let edited = "edited"
    static let osdiScore = "osdi_score"
    static let score = "score"
    static let mosmL = "mosm_l"
    static let percent = "percent"
    static let ipl = "ipl"
    static let rf = "rf"
    static let mm = "mm"
    static let mmp9Positive = "mmp9_positive"
    static let aboutDryEyeSyndrome = "about_dry_eye_syndrome"
    static let dryEyeSyndromeDescription = "dry_eye_syndrome_description"
    static let keyMeasurements = "key_measurements"
    static let dryEyeQuestionnaireDescription = "dry_eye_questionnaire_description"
    static let osmolarityDescription = "osmolarity_description"
    static let meibographyDescription = "meibography_description"
    static let tmhDescription = "tmh_description"
    static let mmp9StatusDescription = "mmp9_status_description"
    static let treatmentOptions = "treatment_options"
    static let artificialTears = "artificial_tears"
    static let artificialTearsDescription = "artificial_tears_description"
    static let warmCompresses = "warm_compresses"
    static let warmCompressesDescription = "warm_compresses_description"
    static let iplRfTreatments = "ipl_rf_treatments"
    static let iplRfTreatmentsDescription = "ipl_rf_treatments_description"
    static let prescriptionMedications = "prescription_medications"
    static let prescriptionMedicationsDescription = "prescription_medications_description"
    static let whenToSeekHelp = "when_to_seek_help"
    static let whenToSeekHelpDescription = "when_to_seek_help_description"
    static let diseaseInformation = "disease_information"
    static let visionMeasurements = "vision_measurements"
    static let ocularSurfaceDiseaseIndex = "ocular_surface_disease_index"
    static let osmolarityExample = "osmolarity_example"
    static let meibographyExample = "meibography_example"
    static let tmhExample = "tmh_example"
    static let followUpReminder = "follow_up_reminder"
    static let iplTreatment = "ipl_treatment"
    static let iplDescription = "ipl_description"
    static let nextIplTreatment = "next_ipl_treatment"
    static let setDate = "set_date"
    static let clearDate = "clear_date"
    static let radioFrequency = "radio_frequency"
    static let rfDescription = "rf_description"
    static let nextRfTreatment = "next_rf_treatment"
    static let nextAppointments = "next_appointments"
    static let nextTreatmentReminder = "next_treatment_reminder"
    static let upcomingTreatments = "upcoming_treatments"
    static let today = "today"
    static let tomorrow = "tomorrow"
    static let days = "days"
    static let notes = "notes"
    static let optionalNotes = "optional_notes"
    static let mmp9Marker = "mmp9_marker"
    static let inflammationMarker = "inflammation_marker"
    static let updateMeasurement = "update_measurement"
    static let saveMeasurement = "save_measurement"
    static let yes = "yes"
    static let no = "no"
    static let note = "note"
    static let optionalNote = "optional_note"
    static let osdiDescription = "osdi_description"
    static let normal = "normal"
    static let mild = "mild"
    static let moderate = "moderate"
    static let severe = "severe"
    static let elevated = "elevated"
    static let high = "high"
    static let low = "low"
    static let veryLow = "very_low"
    static let critical = "critical"
    static let normalRange = "normal_range"
    static let normalRangeOsmolarity = "normal_range_osmolarity"
    static let normalRangeMeibography = "normal_range_meibography"
    static let moderateRange = "moderate_range"
    static let severeRange = "severe_range"
    static let normalRangeTmh = "normal_range_tmh"
    static let mmp9Description = "mmp9_description"
    static let iplDescription2 = "ipl_description_2"
    static let rfDescription2 = "rf_description_2"
    static let rightEye = "right_eye"
    static let leftEye = "left_eye"
    static let noneOfTime = "none_of_time"
    static let someOfTime = "some_of_time"
    static let halfOfTime = "half_of_time"
    static let mostOfTime = "most_of_time"
    static let allOfTime = "all_of_time"
    static let dryEyeAssessment = "dry_eye_assessment"
    static let osdiInstructions1 = "osdi_instructions_1"
    static let osdiInstructions2 = "osdi_instructions_2"
    static let eyeSymptoms = "eye_symptoms"
    static let symptomQuestionPrompt = "symptom_question_prompt"
    static let dailyActivities = "daily_activities"
    static let functionQuestionPrompt = "function_question_prompt"
    static let environmentalFactors = "environmental_factors"
    static let environmentalQuestionPrompt = "environmental_question_prompt"
    static let saveAnswers = "save_answers"
    static let incompleteQuestionnaire = "incomplete_questionnaire"
    static let answerAllQuestions = "answer_all_questions"
    static let osdiScoreCalculation = "osdi_score_calculation"
    static let howCalculated = "how_calculated"
    static let formula = "formula"
    static let sumOfScores = "sum_of_scores"
    static let questionsAnswered = "questions_answered"
    static let responsePointScale = "response_point_scale"
    static let severityClassification = "severity_classification"
    static let requiredField = "required_field"
    static let editMeasurement = "edit_measurement"
    static let editMeasurementWarning = "edit_measurement_warning"
    static let done = "done"
    static let `continue` = "continue"
    
    // MARK: - OSDI Questionnaire Questions
    static let eyesSensitiveLight = "eyes_sensitive_light"
    static let eyesFeelGritty = "eyes_feel_gritty"
    static let painfulSoreEyes = "painful_sore_eyes"
    static let blurredVision = "blurred_vision"
    static let poorVision = "poor_vision"
    static let reading = "reading"
    static let drivingNight = "driving_night"
    static let computerAtm = "computer_atm"
    static let watchingTv = "watching_tv"
    static let windyConditions = "windy_conditions"
    static let lowHumidity = "low_humidity"
    static let airConditioned = "air_conditioned"
    
    // MARK: - Fuchs' Dystrophy
    static let aboutFuchsDystrophy = "about_fuchs_dystrophy"
    static let fuchsDystrophyDescription = "fuchs_dystrophy_description"
    static let trackCornealHealth = "track_corneal_health"
    static let emptyStateFuchsMeasurement = "empty_state_fuchs_measurement"
    static let ecdTooltipDescription = "ecd_tooltip_description"
    static let ecdTooltipNormalRange = "ecd_tooltip_normal_range"
    static let pachymetryTooltipDescription = "pachymetry_tooltip_description"
    static let pachymetryTooltipNormalRange = "pachymetry_tooltip_normal_range"
    static let scoreTooltipDescription = "score_tooltip_description"
    static let scoreTooltipRanges = "score_tooltip_ranges"
    static let vfuchsTooltipDescription = "vfuchs_tooltip_description"
    static let vfuchsTooltipNote = "vfuchs_tooltip_note"
    static let ecdPlaceholder = "ecd_placeholder"
    static let pachymetryPlaceholder = "pachymetry_placeholder"
    static let endothelialCellDensity = "endothelial_cell_density"
    static let cornealThickness = "corneal_thickness"
    static let severityScore = "severity_score"
    static let vFuchsQuestionnaire = "v_fuchs_questionnaire"
    static let visualFunctionCornealHealth = "visual_function_corneal_health"
    static let cellsPerMm2 = "cells_per_mm2"
    static let micrometers = "micrometers"
    static let scale = "scale"
    static let normalRangeEcd = "normal_range_ecd"
    static let normalRangePachymetry = "normal_range_pachymetry"
    static let normalRangeScore = "normal_range_score"
    static let ecdDescription = "ecd_description"
    static let pachymetryDescription = "pachymetry_description"
    static let scoreDescription = "score_description"
    static let vFuchsDescription = "v_fuchs_description"
    static let monitoring = "monitoring"
    static let monitoringDescription = "monitoring_description"
    static let editMeasurementMessage = "edit_measurement_message"
    static let visionAssessment = "vision_assessment"
    static let visualFunctionCornealHealthStatus = "visual_function_corneal_health_status"
    static let pleaseCompleteEvaluation = "please_complete_evaluation"
    static let considerOnlyVisionDifficulties = "consider_only_vision_difficulties"
    static let ifYouWearGlasses = "if_you_wear_glasses"
    static let frequencyAssessment = "frequency_assessment"
    static let howOftenExperience = "how_often_experience"
    static let difficultyAssessment = "difficulty_assessment"
    static let howMuchDifficulty = "how_much_difficulty"
    static let never = "never"
    static let rarely = "rarely"
    static let sometimes = "sometimes"
    static let mostOfTheTime = "most_of_the_time"
    static let allOfTheTime = "all_of_the_time"
    static let noDifficulty = "no_difficulty"
    static let aLittle = "a_little"
    static let moderateDifficulty = "moderate_difficulty"
    static let aLot = "a_lot"
    static let extremeDifficulty = "extreme_difficulty"
    static let totalScore = "total_score"
    static let frequency = "frequency"
    static let difficulty = "difficulty"
    static let source = "source"
    static let sourceFrench = "source_french"
    static let frenchCitation = "french_citation"
    static let copyright = "copyright"
    static let mc8801 = "mc8801"
    
    // MARK: - Fuchs' Dystrophy Questionnaire Questions
    static let fuchsQ1 = "fuchs_q1"
    static let fuchsQ2 = "fuchs_q2"
    static let fuchsQ3 = "fuchs_q3"
    static let fuchsQ4 = "fuchs_q4"
    static let fuchsQ5 = "fuchs_q5"
    static let fuchsQ6 = "fuchs_q6"
    static let fuchsQ7 = "fuchs_q7"
    static let fuchsQ8 = "fuchs_q8"
    static let fuchsQ9 = "fuchs_q9"
    static let fuchsQ10 = "fuchs_q10"
    static let fuchsQ11 = "fuchs_q11"
    static let fuchsQ12 = "fuchs_q12"
    static let fuchsQ13 = "fuchs_q13"
    static let fuchsQ14 = "fuchs_q14"
    static let fuchsQ15 = "fuchs_q15"
    
    // MARK: - Corneal Transplant
    static let aboutCornealTransplant = "about_corneal_transplant"
    static let cornealTransplantDescription = "corneal_transplant_description"
    static let trackCornealTransplantMeasurements = "track_corneal_transplant_measurements"
    static let specularMicroscopy = "specular_microscopy"
    static let intraocularPressure = "intraocular_pressure"
    static let iop = "iop"
    static let noMedicationRecorded = "no_medication_recorded"
    static let noRegimenRecorded = "no_regimen_recorded"
    static let addFirstMeasurementToTrack = "add_first_measurement_to_track"
    static let regraft = "regraft"
    static let secondTransplant = "second_transplant"
    static let medicationRegimen = "medication_regimen"
    static let noRegimen = "no_regimen"
    static let medication = "medication"
    static let steroidRegimen = "steroid_regimen"
    static let cornealTransplantInfo = "corneal_transplant_info"
    static let cornealTransplantSurgicalProcedure = "corneal_transplant_surgical_procedure"
    static let iopDescription = "iop_description"
    static let medicationManagement = "medication_management"
    static let steroidDrops = "steroid_drops"
    static let steroidDropsDescription = "steroid_drops_description"
    static let antibioticDrops = "antibiotic_drops"
    static let antibioticDropsDescription = "antibiotic_drops_description"
    static let otherMedications = "other_medications"
    static let otherMedicationsDescription = "other_medications_description"
    static let warningSigns = "warning_signs"
    static let warningSignsDescription = "warning_signs_description"
    static let monitoringSchedule = "monitoring_schedule"
    static let monitoringScheduleDescription = "monitoring_schedule_description"
    static let addMeasurementTitle = "add_measurement_title"
    static let update = "update"
    static let continueAction = "continue"
    static let measurements = "measurements"
    static let iopPlaceholder = "iop_placeholder"
    static let ecdDescriptionShort = "ecd_description_short"
    static let pachymetryDescriptionShort = "pachymetry_description_short"
    static let iopDescriptionShort = "iop_description_short"
    static let medicationsProcedures = "medications_procedures"
    static let addMedication = "add_medication"
    static let medicationType = "medication_type"
    static let medicationName = "medication_name"
    static let setReminder = "set_reminder"
    static let startDate = "start_date"
    static let pills = "pills"
    static let drops = "drops"
    static let injection = "injection"
    static let everyDay = "every_day"
    static let monitoringGuidelines = "monitoring_guidelines"
    static let firstThreeMonths = "first_three_months"
    static let everyFourSixMonths = "every_four_six_months"
    static let mayChangeFrequency = "may_change_frequency"
    static let repeatAction = "repeat"
    static let customFrequency = "custom_frequency"
    static let setReminderTitle = "set_reminder_title"
    static let medicationReminder = "medication_reminder"
    static let timeToTakeMedication = "time_to_take_medication"
    static let ecdTooltip = "ecd_tooltip"
    static let pachymetryTooltip = "pachymetry_tooltip"
    static let iopTooltip = "iop_tooltip"
    static let regraftTooltip = "regraft_tooltip"
    static let ecdNormalRange = "ecd_normal_range"
    static let pachymetryNormalRange = "pachymetry_normal_range"
    static let iopNormalRange = "iop_normal_range"
    static let validEcdError = "valid_ecd_error"
    static let validPachymetryError = "valid_pachymetry_error"
    static let validIopError = "valid_iop_error"
    static let fillRequiredFields = "fill_required_fields"
    static let enterValidNumbers = "enter_valid_numbers"
    static let enterMedicationName = "enter_medication_name"
    static let enterCustomFrequency = "enter_custom_frequency"
    static let enterCustomReminderFrequency = "enter_custom_reminder_frequency"
    static let endothelialCellDensityTooltip = "endothelial_cell_density_tooltip"
    static let cornealThicknessTooltip = "corneal_thickness_tooltip"
    static let intraocularPressureTooltip = "intraocular_pressure_tooltip"
    static let regraftTooltipDescription = "regraft_tooltip_description"
    
    // MARK: - Units
    static let mmHg = "mmhg"
    
    // MARK: - Medication Regimen
    static let daily = "daily"
    static let weekly = "weekly"
    static let monthly = "monthly"
    static let twiceDaily = "twice_daily"
    static let threeTimesDaily = "three_times_daily"
    static let everyOtherDay = "every_other_day"
    static let asNeeded = "as_needed"
    
    // MARK: - Keratoconus
    static let aboutKeratoconus = "about_keratoconus"
    static let keratoconusDescription = "keratoconus_description"
    static let trackCornealMeasurements = "track_corneal_measurements"
    static let k2Values = "k2_values"
    static let kMaxValues = "k_max_values"
    static let thinnestPachymetry = "thinnest_pachymetry"
    static let epithelialThickness = "epithelial_thickness"
    static let thickestSpot = "thickest_spot"
    static let thinnestSpot = "thinnest_spot"
    static let thickestEpithelialSpot = "thickest_epithelial_spot"
    static let thinnestEpithelialSpot = "thinnest_epithelial_spot"
    static let keratoconusRiskScore = "keratoconus_risk_score"
    static let lowRisk = "low_risk"
    static let highRisk = "high_risk"
    static let crosslinkingPerformed = "crosslinking_performed"
    static let k2Tooltip = "k2_tooltip"
    static let kMaxTooltip = "k_max_tooltip"
    static let epithelialTooltip = "epithelial_tooltip"
    static let riskScoreTooltip = "risk_score_tooltip"
    static let normalRangeK2 = "normal_range_k2"
    static let normalRangeKMax = "normal_range_k_max"
    static let normalRangePachymetryKeratoconus = "normal_range_pachymetry_keratoconus"
    static let normalRangeEpithelial = "normal_range_epithelial"
    static let riskScoreRange = "risk_score_range"
    static let steepestCornealCurvature = "steepest_corneal_curvature"
    static let maximumCornealCurvature = "maximum_corneal_curvature"
    static let thinnestPointCornea = "thinnest_point_cornea"
    static let cornealEpitheliumThickness = "corneal_epithelium_thickness"
    static let compositeScore = "composite_score"
    static let cylindricalIncrease = "cylindrical_increase"
    static let visionLoss = "vision_loss"
    static let crossLinking = "cross_linking"
    static let deleteMeasurement = "delete_measurement"
    static let deleteMeasurementConfirmation = "delete_measurement_confirmation"
    static let deleteConfirmation = "delete_confirmation"
    static let deleteConfirmationMessage = "delete_confirmation_message"
    static let k2Placeholder = "k2_placeholder"
    static let kMaxPlaceholder = "k_max_placeholder"
    static let epithelialPlaceholder = "epithelial_placeholder"
    static let thickestEpithelialPlaceholder = "thickest_epithelial_placeholder"
    static let thinnestEpithelialPlaceholder = "thinnest_epithelial_placeholder"
    static let riskIndicators = "risk_indicators"
    static let procedures = "procedures"
    static let crossLinkingPerformed = "cross_linking_performed"
    static let notesPlaceholder = "notes_placeholder"
    static let selectDateTime = "select_date_time"
    static let keratoconusInfo = "keratoconus_info"
    static let keratoconusSurgicalProcedure = "keratoconus_surgical_procedure"
    static let crossLinkingCxl = "cross_linking_cxl"
    static let crossLinkingDescription = "cross_linking_description"
    static let specialtyContactLenses = "specialty_contact_lenses"
    static let specialtyLensesDescription = "specialty_lenses_description"
    static let intacs = "intacs"
    static let intacsDescription = "intacs_description"
    static let keratoconusInformation = "keratoconus_information"
    static let diopters = "diopters"
    static let normalThickness = "normal_thickness"
    static let normalValues = "normal_values"
    static let higherValues = "higher_values"
    static let importantForTracking = "important_for_tracking"
    static let thinningMayIndicate = "thinning_may_indicate"
    static let thinningInAreas = "thinning_in_areas"
    static let compositeScoreDescription = "composite_score_description"
    static let higherScores = "higher_scores"
    static let procedureStrengthens = "procedure_strengthens"
    static let customDesignedLenses = "custom_designed_lenses"
    static let smallCornealInserts = "small_corneal_inserts"
    static let contactDoctor = "contact_doctor"
    static let rapidChanges = "rapid_changes"
    static let increasedSensitivity = "increased_sensitivity"
    static let difficultyWithLenses = "difficulty_with_lenses"
    static let mayIndicateProgression = "may_indicate_progression"
    static let increaseInAstigmatism = "increase_in_astigmatism"
    static let patientReportedDecreaseInVision = "patient_reported_decrease_in_vision"
    static let cornealEpitheliumThickestPoint = "corneal_epithelium_thickest_point"
    static let cornealEpitheliumThinnestPoint = "corneal_epithelium_thinnest_point"
    static let subjectiveVisionLoss = "subjective_vision_loss"
    
    // MARK: - Glaucoma
    static let aboutGlaucoma = "about_glaucoma"
    static let glaucomaDescription = "glaucoma_description"
    static let retinalNerveFiberLayer = "retinal_nerve_fiber_layer"
    static let rnfl = "rnfl"
    static let rnflSuperior = "rnfl_superior"
    static let rnflInferior = "rnfl_inferior"
    static let macularGcc = "macular_gcc"
    static let meanDefect = "mean_defect"
    static let md = "md"
    static let patternStandardDeviation = "pattern_standard_deviation"
    static let psd = "psd"
    static let visualFieldChange = "visual_field_change"
    static let rnflChange = "rnfl_change"
    static let familyHistory = "family_history"
    static let lasikSurgery = "lasik_surgery"
    static let newEyeDrops = "new_eye_drops"
    static let eyeDropsDetails = "eye_drops_details"
    static let medicationProcedures = "medication_procedures"
    static let glaucomaInformation = "glaucoma_information"
    static let visualFieldParameters = "visual_field_parameters"
    static let octMeasurements = "oct_measurements"
    static let riskFactors = "risk_factors"
    static let mdTooltip = "md_tooltip"
    static let psdTooltip = "psd_tooltip"
    static let rnflTooltip = "rnfl_tooltip"
    static let gccTooltip = "gcc_tooltip"
    static let normalRangeIop = "normal_range_iop"
    static let normalRangeMd = "normal_range_md"
    static let normalRangePsd = "normal_range_psd"
    static let normalRangeRnfl = "normal_range_rnfl"
    static let normalRangeGcc = "normal_range_gcc"
    static let mdDescription = "md_description"
    static let psdDescription = "psd_description"
    static let rnflDescription = "rnfl_description"
    static let gccDescription = "gcc_description"
    static let visualFieldChangeDescription = "visual_field_change_description"
    static let rnflChangeDescription = "rnfl_change_description"
    static let familyHistoryDescription = "family_history_description"
    static let lasikSurgeryDescription = "lasik_surgery_description"
    static let newEyeDropsDescription = "new_eye_drops_description"
    static let eyeDropsDetailsDescription = "eye_drops_details_description"
    static let mdPlaceholder = "md_placeholder"
    static let psdPlaceholder = "psd_placeholder"
    static let rnflPlaceholder = "rnfl_placeholder"
    static let rnflSuperiorPlaceholder = "rnfl_superior_placeholder"
    static let rnflInferiorPlaceholder = "rnfl_inferior_placeholder"
    static let gccPlaceholder = "gcc_placeholder"
    static let eyeDropsPlaceholder = "eye_drops_placeholder"
    static let rnflSuperotemporal = "rnfl_superotemporal"
    static let rnflInferotemporal = "rnfl_inferotemporal"
    static let superiorQuadrantThickness = "superior_quadrant_thickness"
    static let inferiorQuadrantThickness = "inferior_quadrant_thickness"
    static let macularGanglionCellComplex = "macular_ganglion_cell_complex"
    static let ganglionCellComplexThickness = "ganglion_cell_complex_thickness"
    static let averageSensitivityLoss = "average_sensitivity_loss"
    static let irregularityVisualFieldLoss = "irregularity_visual_field_loss"
    static let thicknessNerveFibers = "thickness_nerve_fibers"
    static let thicknessGanglionCells = "thickness_ganglion_cells"
    static let elevatedIopRiskFactor = "elevated_iop_risk_factor"
    static let progressivelyNegativeValues = "progressively_negative_values"
    static let increasingPsdProgression = "increasing_psd_progression"
    static let rnflThinningProgression = "rnfl_thinning_progression"
    static let gccThinningEarlyDamage = "gcc_thinning_early_damage"
    static let familyHistoryIncreasesRisk = "family_history_increases_risk"
    static let lasikAffectsIopMeasurements = "lasik_affects_iop_measurements"
    static let contactDoctorImmediately = "contact_doctor_immediately"
    static let visionChangesEyePain = "vision_changes_eye_pain"
    static let severeHeadachesHalos = "severe_headaches_halos"
    static let acuteGlaucomaEpisode = "acute_glaucoma_episode"
    static let db = "db"
    
    // MARK: - Retinal Injections
    static let aboutRetinaInjections = "about_retina_injections"
    static let retinaInjectionsDescription = "retina_injections_description"
    static let trackRetinaInjectionTreatments = "track_retina_injection_treatments"
    static let injectionCalendar = "injection_calendar"
    static let centralRetinalThickness = "central_retinal_thickness"
    static let crtMeasurement = "crt_measurement"
    static let visualAcuity = "visual_acuity"
    static let visionMeasurement = "vision_measurement"
    static let upcomingFollowUp = "upcoming_follow_up"
    static let injectionDetails = "injection_details"
    static let noInjectionDetailsFound = "no_injection_details_found"
    static let noRecordedInjectionsForDate = "no_recorded_injections_for_date"
    static let injectionTime = "injection_time"
    static let nextAppointment = "next_appointment"
    static let notSet = "not_set"
    static let newInjection = "new_injection"
    static let retinaInjectionInfo = "retina_injection_info"
    static let retinaInjectionsUsedToTreat = "retina_injections_used_to_treat"
    static let keyMeasurementsRetina = "key_measurements_retina"
    static let centralRetinaThicknessCrt = "central_retina_thickness_crt"
    static let thicknessCentralRetina = "thickness_central_retina"
    static let higherValuesMayIndicate = "higher_values_may_indicate"
    static let visionVisualAcuity = "vision_visual_acuity"
    static let tracksVisionChanges = "tracks_vision_changes"
    static let injectionTimeline = "injection_timeline"
    static let datesMedicationsInjection = "dates_medications_injection"
    static let newInjectionIndicates = "new_injection_indicates"
    static let whenNewMedication = "when_new_medication"
    static let followUpReminders = "follow_up_reminders"
    static let helpsRememberAppointments = "helps_remember_appointments"
    static let treatmentGoals = "treatment_goals"
    static let reduceRetinalSwelling = "reduce_retinal_swelling"
    static let maintainImproveVision = "maintain_improve_vision"
    static let preventFurtherVisionLoss = "prevent_further_vision_loss"
    static let minimizeTreatmentBurden = "minimize_treatment_burden"
    static let whenToSeekHelpRetina = "when_to_seek_help_retina"
    static let contactDoctorSuddenVision = "contact_doctor_sudden_vision"
    static let suddenVisionLoss = "sudden_vision_loss"
    static let increasedFloaters = "increased_floaters"
    static let flashesOfLight = "flashes_of_light"
    static let eyePain = "eye_pain"
    static let retinaInjection = "retina_injection"
    static let editInjection = "edit_injection"
    static let addInjection = "add_injection"
    static let injectionDetailsTitle = "injection_details_title"
    static let newMedicationQuestion = "new_medication_question"
    static let firstTimeUsingMedication = "first_time_using_medication"
    static let injectionMedication = "injection_medication"
    static let visionMeasurementsTitle = "vision_measurements_title"
    static let bestCorrectedVision = "best_corrected_vision"
    static let visualAcuityDescription = "visual_acuity_description"
    static let centralRetinalThicknessTitle = "central_retinal_thickness_title"
    static let crtMeasurementDescription = "crt_measurement_description"
    static let followUpReminderTitle = "follow_up_reminder_title"
    static let clear = "clear"
    static let set = "set"
    static let nextAppointmentColon = "next_appointment_colon"
    static let followUpAppointment = "follow_up_appointment"
    static let notesTitle = "notes_title"
    static let optionalNotesRetina = "optional_notes_retina"
    static let editInjectionWarning = "edit_injection_warning"
    static let modifyExistingInjection = "modify_existing_injection"
    static let actionCannotBeUndone = "action_cannot_be_undone"
    static let doYouWantToContinue = "do_you_want_to_continue"
    static let medicationTooltip = "medication_tooltip"
    static let medicationUsedForInjection = "medication_used_for_injection"
    static let commonMedicationsInclude = "common_medications_include"
    static let avastinLucentisEylea = "avastin_lucentis_eylea"
    static let newMedicationsShouldBeTracked = "new_medications_should_be_tracked"
    static let bestVisionAchievable = "best_vision_achievable"
    static let measuredInSnellenNotation = "measured_in_snellen_notation"
    static let lowerNumbersIndicateBetter = "lower_numbers_indicate_better"
    static let thicknessCentralRetinaTooltip = "thickness_central_retina_tooltip"
    static let highCrtValuesMayIndicate = "high_crt_values_may_indicate"
    static let swellingFluidAccumulation = "swelling_fluid_accumulation"
    static let normalRangeCrt = "normal_range_crt"
    static let setReminderNextAppointment = "set_reminder_next_appointment"
    static let stayOnTrackTreatment = "stay_on_track_treatment"
    static let regularMonitoringEssential = "regular_monitoring_essential"
    static let optimalOutcomes = "optimal_outcomes"
    static let pleaseEnterValidCrt = "please_enter_valid_crt"
    static let mustBeLoggedInAdd = "must_be_logged_in_add"
    static let mustBeLoggedInView = "must_be_logged_in_view"
    static let mustBeLoggedInDelete = "must_be_logged_in_delete"
    static let invalidMeasurementId = "invalid_measurement_id"
    static let failedToFetchMeasurements = "failed_to_fetch_measurements"
    static let failedToAddMeasurement = "failed_to_add_measurement"
    static let failedToDeleteMeasurement = "failed_to_delete_measurement"
    
    // MARK: - Date and Time
    static let reminderDate = "reminder_date"
    
    // MARK: - Missing Keys for Hardcoded Strings
    static let editingExistingMeasurement = "editing_existing_measurement"
    static let saving = "saving"
    static let getHelp = "get_help"
    static let retrying = "retrying"
    static let retry = "retry"
    static let retryOperation = "retry_operation"
    static let doubleTapToRetry = "double_tap_to_retry"
    static let somethingWentWrong = "something_went_wrong"
    static let dismiss = "dismiss"
    static let errorOccurred = "error_occurred"
    static let unknownError = "unknown_error"
    static let anErrorOccurred = "an_error_occurred"
    static let anUnexpectedErrorOccurred = "an_unexpected_error_occurred"
    static let editingThisMeasurementWillMark = "editing_this_measurement_will_mark"
    static let areYouSureYouWantToContinue = "are_you_sure_you_want_to_continue"
    static let getStarted = "get_started"
    static let back = "back"
    static let next = "next"
    static let en = "en"
    static let fr = "fr"
    
    // MARK: - Additional Missing Keys
    static let understandingEndothelialCellDensity = "understanding_endothelial_cell_density"
    static let understandingCornealThickness = "understanding_corneal_thickness"
    static let understandingIntraocularPressure = "understanding_intraocular_pressure"
    static let understandingCornealCurvature = "understanding_corneal_curvature"
    static let understandingEpithelialThickness = "understanding_epithelial_thickness"
    static let understandingRiskScores = "understanding_risk_scores"
    static let understandingSymptomScores = "understanding_symptom_scores"
    static let understandingTearOsmolarity = "understanding_tear_osmolarity"
    static let understandingMeibomianGlandFunction = "understanding_meibomian_gland_function"
    static let understandingTearMeniscusHeight = "understanding_tear_meniscus_height"
    static let understandingRNFLThickness = "understanding_rnfl_thickness"
    static let understandingMacularGCC = "understanding_macular_gcc"
    static let understandingMeanDefect = "understanding_mean_defect"
    static let understandingPatternStandardDeviation = "understanding_pattern_standard_deviation"
    static let understandingCentralRetinaThickness = "understanding_central_retina_thickness"
    static let understandingVisualAcuity = "understanding_visual_acuity"
    static let understandingSeverityScores = "understanding_severity_scores"
    static let welcomeTo = "welcome_to"
    static let specializedEyeCare = "specialized_eye_care"
    static let atTheForefrontOfOphthalmology = "at_the_forefront_of_ophthalmology"
    static let thankYouForInstalling = "thank_you_for_installing"
    static let pleaseReviewAndAccept = "please_review_and_accept"
    static let iConsentToHauteVision = "i_consent_to_haute_vision"
    static let every = "every"
    static let redPointsIndicateRegraft = "red_points_indicate_regraft"
    static let recommended = "recommended"
    static let todo = "todo"
    static let selectedDataPoint = "selected_data_point"
    static let date = "date"
    static let value = "value"
    static let tapOnDataPoints = "tap_on_data_points"
    static let rnflOverall = "rnfl_overall"
    static let addYourFirstMeasurement = "add_your_first_measurement"
    static let sourceSchiffman = "source_schiffman"
    static let osdi12 = "osdi12"
    static let wouldYouLikeToCreate = "would_you_like_to_create"
    static let sendPasswordResetEmail = "send_password_reset_email"
    static let checkYourEmail = "check_your_email"
    static let forgotPassword = "forgot_password"
    static let signIn = "sign_in"
    static let dontHaveAccount = "dont_have_account"
    static let signUp = "sign_up"
    static let alreadyHaveAccount = "already_have_account"
    static let noUserDataAvailable = "no_user_data_available"
    static let userSessionExists = "user_session_exists"
    static let noUserSession = "no_user_session"
    static let hauteVisionOphthalmologyClinic = "haute_vision_ophthalmology_clinic"
    static let montrealH3W0A9 = "montreal_h3w_0a9"
    static let remindersFor = "reminders_for"
    static let noRemindersForThisDay = "no_reminders_for_this_day"
    static let remindersFunctionalityWillBeAdded = "reminders_functionality_will_be_added"
    static let addReminderFunctionalityComingSoon = "add_reminder_functionality_coming_soon"
    static let rightEyeIndicator = "right_eye_indicator"
    static let reset = "reset"
    
    // MARK: - Tooltip Titles
    static let tooltipTitleEcd = "tooltip_title_ecd"
    static let tooltipTitlePachymetry = "tooltip_title_pachymetry"
    static let tooltipTitleIop = "tooltip_title_iop"
    static let tooltipTitleMedication = "tooltip_title_medication"
    static let tooltipTitleVision = "tooltip_title_vision"
    static let tooltipTitleCrt = "tooltip_title_crt"
    static let tooltipTitleReminder = "tooltip_title_reminder"
    static let tooltipTitleK2 = "tooltip_title_k2"
    static let tooltipTitleKMax = "tooltip_title_kmax"
    static let tooltipTitleEpithelial = "tooltip_title_epithelial"
    static let tooltipTitleRiskScore = "tooltip_title_risk_score"
    static let tooltipTitleScore = "tooltip_title_score"
    static let tooltipTitleVfuchs = "tooltip_title_vfuchs"
    static let tooltipTitleQuestionnaire = "tooltip_title_questionnaire"
    static let tooltipTitleOsmolarity = "tooltip_title_osmolarity"
    static let tooltipTitleMeibography = "tooltip_title_meibography"
    static let tooltipTitleTmh = "tooltip_title_tmh"
    static let tooltipTitleMmp9 = "tooltip_title_mmp9"
    static let tooltipTitleIpl = "tooltip_title_ipl"
    static let tooltipTitleRf = "tooltip_title_rf"
    static let tooltipTitleMd = "tooltip_title_md"
    static let tooltipTitlePsd = "tooltip_title_psd"
    static let tooltipTitleRnfl = "tooltip_title_rnfl"
    static let tooltipTitleGcc = "tooltip_title_gcc"
    static let tooltipTitleRegraft = "tooltip_title_regraft"
    
    // MARK: - Tooltip Descriptions
    static let tooltipDescEcd = "tooltip_desc_ecd"
    static let tooltipDescPachymetry = "tooltip_desc_pachymetry"
    static let tooltipDescIop = "tooltip_desc_iop"
    static let tooltipDescMedication = "tooltip_desc_medication"
    static let tooltipDescVision = "tooltip_desc_vision"
    static let tooltipDescCrt = "tooltip_desc_crt"
    static let tooltipDescReminder = "tooltip_desc_reminder"
    static let tooltipDescK2 = "tooltip_desc_k2"
    static let tooltipDescKMax = "tooltip_desc_kmax"
    static let tooltipDescEpithelial = "tooltip_desc_epithelial"
    static let tooltipDescRiskScore = "tooltip_desc_risk_score"
    static let tooltipDescScore = "tooltip_desc_score"
    static let tooltipDescVfuchs = "tooltip_desc_vfuchs"
    static let tooltipDescQuestionnaire = "tooltip_desc_questionnaire"
    static let tooltipDescOsmolarity = "tooltip_desc_osmolarity"
    static let tooltipDescMeibography = "tooltip_desc_meibography"
    static let tooltipDescTmh = "tooltip_desc_tmh"
    static let tooltipDescMmp9 = "tooltip_desc_mmp9"
    static let tooltipDescIpl = "tooltip_desc_ipl"
    static let tooltipDescRf = "tooltip_desc_rf"
    static let tooltipDescMd = "tooltip_desc_md"
    static let tooltipDescPsd = "tooltip_desc_psd"
    static let tooltipDescRnfl = "tooltip_desc_rnfl"
    static let tooltipDescGcc = "tooltip_desc_gcc"
    static let tooltipDescRegraft = "tooltip_desc_regraft"
    
    // MARK: - Error Messages
    static let networkErrorPrefix = "network_error_prefix"
    static let authenticationErrorPrefix = "authentication_error_prefix"
    static let validationErrorPrefix = "validation_error_prefix"
    static let databaseErrorPrefix = "database_error_prefix"
    static let unexpectedErrorPrefix = "unexpected_error_prefix"
    static let networkErrorRecovery = "network_error_recovery"
    static let authenticationErrorRecovery = "authentication_error_recovery"
    static let validationErrorRecovery = "validation_error_recovery"
    static let databaseErrorRecovery = "database_error_recovery"
    static let unexpectedErrorRecovery = "unexpected_error_recovery"
    
    // MARK: - Accessibility
    static let showInformation = "show_information"
    static let tapViewAdditionalInfo = "tap_view_additional_info"
}

// MARK: - Localized Strings
struct LocalizedStrings {
    private static var strings: [Language: [String: String]] = [:]
    
    // Load translations from JSON files
    static func loadTranslations() {
        guard strings.isEmpty else { return } // Only load once
        
        // Try multiple paths to find JSON files
        var enURL: URL?
        var frURL: URL?
        
        // Try with subdirectory first
        enURL = Bundle.main.url(forResource: "en", withExtension: "json", subdirectory: "Localization")
        frURL = Bundle.main.url(forResource: "fr", withExtension: "json", subdirectory: "Localization")
        
        // If not found, try without subdirectory
        if enURL == nil {
            enURL = Bundle.main.url(forResource: "en", withExtension: "json")
        }
        if frURL == nil {
            frURL = Bundle.main.url(forResource: "fr", withExtension: "json")
        }
        
        // Load English translations
        if let url = enURL,
           let data = try? Data(contentsOf: url),
           let dict = try? JSONDecoder().decode([String: String].self, from: data) {
            strings[.english] = dict
            print("✅ Loaded \(dict.count) English translations")
        } else {
            print("❌ Failed to load English translations. URL: \(enURL?.path ?? "nil")")
            strings[.english] = [:]
        }
        
        // Load French translations
        if let url = frURL,
           let data = try? Data(contentsOf: url),
           let dict = try? JSONDecoder().decode([String: String].self, from: data) {
            strings[.french] = dict
            print("✅ Loaded \(dict.count) French translations")
        } else {
            print("❌ Failed to load French translations. URL: \(frURL?.path ?? "nil")")
            strings[.french] = [:]
        }
    }
    
    // Initialize translations on first access
    private static func ensureLoaded() {
        if strings.isEmpty {
            loadTranslations()
        }
    }
    
    static func localizedString(for key: String, language: Language = LocalizationManager.shared.currentLanguage) -> String {
        ensureLoaded()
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


