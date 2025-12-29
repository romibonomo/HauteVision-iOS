# Localization Checklist - Hardcoded Strings Found

## Summary
Found **78+ hardcoded UI strings** that need to be localized in French. These strings appear in newly created files and need to be added to the LocalizationManager.

## 🔴 Critical Hardcoded Strings Found

### 1. SharedComponents.swift
```swift
Line 85: "Error" -> needs localization key "error"
Line 139: "Show information" -> needs key "show_information"
Line 140: "Tap to view additional information" -> needs key "tap_view_additional_info"

// Tooltip Titles (Lines 234-258)
"Endothelial Cell Density" -> needs key "endothelial_cell_density"
"Pachymetry" -> needs key "pachymetry"
"Intraocular Pressure" -> needs key "intraocular_pressure"
"Medication" -> needs key "medication"
"Visual Acuity" -> needs key "visual_acuity"
"Central Retinal Thickness" -> needs key "central_retinal_thickness"
"Reminder" -> needs key "reminder"
"K2 Value" -> needs key "k2_value"
"K Max Value" -> needs key "k_max_value"
"Epithelial Thickness" -> needs key "epithelial_thickness"
"Risk Score" -> needs key "risk_score"
"Severity Score" -> needs key "severity_score"
"VFuchs Questionnaire" -> needs key "vfuchs_questionnaire"
"OSDI Questionnaire" -> needs key "osdi_questionnaire"
"Tear Osmolarity" -> needs key "tear_osmolarity"
"Meibography" -> needs key "meibography"
"Tear Meniscus Height" -> needs key "tear_meniscus_height"
"MMP-9" -> needs key "mmp9"
"IPL Treatment" -> needs key "ipl_treatment"
"Radio Frequency" -> needs key "radio_frequency"
"Mean Defect" -> needs key "mean_defect"
"Pattern Standard Deviation" -> needs key "pattern_standard_deviation"
"RNFL Thickness" -> needs key "rnfl_thickness"
"Macular GCC" -> needs key "macular_gcc"
"Regraft Status" -> needs key "regraft_status"
```

### 2. BaseDataEntryView.swift
```swift
Line 47: "Editing existing measurement" -> needs key "editing_existing_measurement"
Line 69: "Cancel" -> needs key "cancel" (already exists)
Line 91: "Saving..." -> needs key "saving"
Line 91: "Update" -> needs key "update"
Line 91: "Save" -> needs key "save" (already exists)
Line 114: "Error" -> needs key "error" (already exists)
Line 121: "Edit Warning" -> needs key "edit_warning"
Line 122: "Continue" -> needs key "continue"
Line 126: "Cancel" -> needs key "cancel" (already exists)
Line 130: "Editing this measurement will mark it as modified. Are you sure you want to continue?" -> needs key "edit_measurement_warning"
Line 221: "Show {title} information" -> needs key "show_info_for"
Line 229: "Empty" -> needs key "empty"
Line 267: "Show {title} information" -> needs key "show_info_for"
Line 276: "On" -> needs key "on"
Line 276: "Off" -> needs key "off"
Line 314: "Show {title} information" -> needs key "show_info_for"
```

### 3. ErrorHandling.swift
```swift
Line 23-40: Error messages need localization
"Network Error: {message}" -> needs key "network_error_message"
"Authentication Error: {message}" -> needs key "authentication_error_message"
"Validation Error: {message}" -> needs key "validation_error_message"
"Database Error: {message}" -> needs key "database_error_message"
"Unexpected Error: {message}" -> needs key "unexpected_error_message"

Line 47-56: Recovery suggestions
"Please check your internet connection and try again." -> needs key "check_internet_connection"
"Please sign in again or contact support if the problem persists." -> needs key "please_sign_in_again"
"Please check your input and try again." -> needs key "check_input_try_again"
"There was a problem saving your data. Please try again." -> needs key "problem_saving_data"
"An unexpected error occurred. Please try again or contact support." -> needs key "unexpected_error_occurred"

Line 88: "Error" -> needs key "error"
Line 93: "Get Help" -> needs key "get_help"
Line 101: "An error occurred" -> needs key "an_error_occurred"
Line 148: "Retrying..." -> needs key "retrying"
Line 148: "Retry" -> needs key "retry"
Line 158: "Retry operation" -> needs key "retry_operation"
Line 159: "Double tap to retry the failed operation" -> needs key "double_tap_to_retry"
Line 185: "Something went wrong" -> needs key "something_went_wrong"
Line 189: "An unexpected error occurred" -> needs key "unexpected_error_occurred"
Line 204: "Dismiss" -> needs key "dismiss"
Line 226: "Error occurred" -> needs key "error_occurred"
Line 226: "Unknown error" -> needs key "unknown_error"
```

### 4. KeratoconusDataEntryView.swift
```swift
Line 61: "Date & Time" -> needs key "date_and_time"
Line 78: "Date and time selection" -> needs key "date_time_selection"
Line 80: "Double tap to change date and time" -> needs key "double_tap_change_date_time"
Line 93: "Select Date & Time" -> needs key "select_date_time"
Line 97: "Done" -> needs key "done"
Line 105: "K2 Value" -> needs key "k2_value"
Line 109: "Enter K2 value" -> needs key "enter_k2_value"
Line 118: "K Max Value" -> needs key "k_max_value"
Line 122: "Enter K Max value" -> needs key "enter_k_max_value"
Line 134: "Thinnest Pachymetry" -> needs key "thinnest_pachymetry"
Line 135: "Enter pachymetry value" -> needs key "enter_pachymetry_value"
Line 148: "Thickest Epithelial Spot" -> needs key "thickest_epithelial_spot"
Line 149: "Enter thickest value" -> needs key "enter_thickest_value"
Line 157: "Thinnest Epithelial Spot" -> needs key "thinnest_epithelial_spot"
Line 158: "Enter thinnest value" -> needs key "enter_thinnest_value"
Line 171: "Keratoconus Risk Score" -> needs key "keratoconus_risk_score"
Line 181: "Risk score selection" -> needs key "risk_score_selection"
Line 191: "Clinical Findings" -> needs key "clinical_findings"
Line 195: "Documented Cylindrical Increase" -> needs key "documented_cylindrical_increase"
Line 200: "Subjective Vision Loss" -> needs key "subjective_vision_loss"
Line 205: "Has Cross Linking" -> needs key "has_cross_linking"
Line 215: "Notes" -> needs key "notes"
Line 217: "Add any additional notes..." -> needs key "add_additional_notes"
Line 219: "Notes field" -> needs key "notes_field"
```

### 5. GlaucomaDataEntryView.swift
```swift
Line 67: "Date & Time" -> needs key "date_and_time"
Line 84: "Date and time selection" -> needs key "date_time_selection"
Line 91: "Select Date & Time" -> needs key "select_date_time"
Line 98: "Select Date & Time" -> needs key "select_date_time"
Line 102: "Done" -> needs key "done"
Line 112: "Intraocular Pressure (IOP)" -> needs key "intraocular_pressure_iop"
Line 115: "Enter IOP value" -> needs key "enter_iop_value"
Line 125: "IOP Time: {time}" -> needs key "iop_time"
Line 132: "IOP measurement time" -> needs key "iop_measurement_time"
Line 141: "IOP Measurement Time" -> needs key "iop_measurement_time"
Line 148: "IOP Time" -> needs key "iop_time"
Line 151: "Done" -> needs key "done"
Line 162: "Visual Field Parameters" -> needs key "visual_field_parameters"
Line 166: "Mean Defect (MD)" -> needs key "mean_defect_md"
Line 166: "Enter MD value" -> needs key "enter_md_value"
Line 175: "Pattern Standard Deviation (PSD)" -> needs key "pattern_standard_deviation_psd"
Line 175: "Enter PSD value" -> needs key "enter_psd_value"
Line 186: "OCT Measurements" -> needs key "oct_measurements"
Line 190: "RNFL Overall" -> needs key "rnfl_overall"
Line 191: "Enter overall RNFL" -> needs key "enter_overall_rnfl"
Line 201: "RNFL Superior" -> needs key "rnfl_superior"
Line 202: "Superior" -> needs key "superior"
Line 210: "RNFL Inferior" -> needs key "rnfl_inferior"
Line 211: "Inferior" -> needs key "inferior"
Line 220: "Macular GCC" -> needs key "macular_gcc"
Line 221: "Enter GCC value" -> needs key "enter_gcc_value"
Line 232: "Clinical Changes" -> needs key "clinical_changes"
Line 236: "Visual Field Change" -> needs key "visual_field_change"
Line 241: "RNFL Change" -> needs key "rnfl_change"
Line 250: "Patient History" -> needs key "patient_history"
Line 254: "Glaucoma Family History" -> needs key "glaucoma_family_history"
Line 259: "LASIK Surgery History" -> needs key "lasik_surgery_history"
Line 268: "Medication Changes" -> needs key "medication_changes"
Line 272: "New Eye Drops" -> needs key "new_eye_drops"
Line 278: "Eye Drops Details" -> needs key "eye_drops_details"
Line 279: "Describe the new eye drops" -> needs key "describe_new_eye_drops"
Line 290: "Notes" -> needs key "notes"
Line 292: "Add any additional notes..." -> needs key "add_additional_notes"
Line 294: "Notes field" -> needs key "notes_field"
```

### 6. Other Files
```swift
// MyHealthView.swift
Line 28: "HauteVision logo" -> needs key "hautevision_logo"
Line 50: "Corneal Health" -> needs key "corneal_health"
Line 51: "Tap to view corneal health information and measurements" -> needs key "tap_view_corneal_health"

// HauteVisionApp.swift
Line 75: "Medication Reminder" -> needs key "medication_reminder"
Line 118: "App Launch" -> technical logging, can stay
Line 122: "Memory warning received" -> technical logging, can stay
```

## 📝 Required Localization Keys to Add

### English Keys Needed:
```swift
// Tooltips
"show_information", "tap_view_additional_info",
"k2_value", "k_max_value", "epithelial_thickness", "risk_score",
"tear_osmolarity", "meibography", "tear_meniscus_height", "mmp9",
"ipl_treatment", "radio_frequency", "mean_defect",
"pattern_standard_deviation", "macular_gcc",

// Common UI
"editing_existing_measurement", "saving", "update", "edit_warning",
"continue", "edit_measurement_warning", "empty", "on", "off",
"show_info_for", "done", "notes_field", "add_additional_notes",

// Error Handling
"network_error_message", "authentication_error_message",
"validation_error_message", "database_error_message",
"unexpected_error_message", "check_internet_connection",
"please_sign_in_again", "check_input_try_again",
"problem_saving_data", "unexpected_error_occurred", "get_help",
"an_error_occurred", "retrying", "retry", "retry_operation",
"double_tap_to_retry", "something_went_wrong", "dismiss",
"error_occurred", "unknown_error",

// Data Entry Fields
"date_and_time", "date_time_selection", "double_tap_change_date_time",
"select_date_time", "enter_k2_value", "enter_k_max_value",
"thinnest_pachymetry", "enter_pachymetry_value",
"thickest_epithelial_spot", "enter_thickest_value",
"thinnest_epithelial_spot", "enter_thinnest_value",
"keratoconus_risk_score", "risk_score_selection",
"clinical_findings", "documented_cylindrical_increase",
"subjective_vision_loss", "has_cross_linking",

// Glaucoma Fields
"intraocular_pressure_iop", "enter_iop_value", "iop_time",
"iop_measurement_time", "visual_field_parameters",
"mean_defect_md", "enter_md_value",
"pattern_standard_deviation_psd", "enter_psd_value",
"oct_measurements", "rnfl_overall", "enter_overall_rnfl",
"rnfl_superior", "superior", "rnfl_inferior", "inferior",
"enter_gcc_value", "clinical_changes", "visual_field_change",
"rnfl_change", "patient_history", "glaucoma_family_history",
"lasik_surgery_history", "medication_changes", "new_eye_drops",
"eye_drops_details", "describe_new_eye_drops",

// Accessibility
"hautevision_logo", "tap_view_corneal_health",
```

### French Translations Needed:
All of the above keys need French translations added to the LocalizationManager.

## ✅ Recommendation

Due to the large number of hardcoded strings (78+), I recommend:

1. **Add all missing keys** to the `LocalizedStringKey` struct in LocalizationManager.swift
2. **Add English translations** to the English dictionary section (`.english` case)
3. **Add French translations** to the French dictionary section (`.french` case)
4. **Replace all hardcoded strings** with `.localized()` calls

This will ensure complete localization support and consistency across the entire application.

