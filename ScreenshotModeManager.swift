//
//  ScreenshotModeManager.swift
//  HauteVision
//
//  Created by AI Assistant on 2025-01-27.
//

import Foundation
import SwiftUI

@MainActor
class ScreenshotModeManager: ObservableObject {
    static let shared = ScreenshotModeManager()
    
    @Published var isScreenshotMode: Bool = false
    
    private init() {
        // Load screenshot mode state from UserDefaults
        self.isScreenshotMode = UserDefaults.standard.bool(forKey: "screenshotMode")
    }
    
    func toggleScreenshotMode() {
        isScreenshotMode.toggle()
        UserDefaults.standard.set(isScreenshotMode, forKey: "screenshotMode")
    }
    
    func enableScreenshotMode() {
        isScreenshotMode = true
        UserDefaults.standard.set(true, forKey: "screenshotMode")
    }
    
    func disableScreenshotMode() {
        isScreenshotMode = false
        UserDefaults.standard.set(false, forKey: "screenshotMode")
    }
}

// MARK: - Sample Data for Screenshots
extension ScreenshotModeManager {
    
    // Sample Glaucoma Measurements
    static let sampleGlaucomaMeasurements: [GlaucomaMeasurement] = [
        GlaucomaMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
            eye: .OD,
            hasGlaucomaFamilyHistory: true,
            hasLasikSurgery: false,
            iop: 18.5,
            iopTime: Date(),
            meanDefect: -2.1,
            patternStandardDeviation: 1.8,
            rnflOverall: 95,
            rnflSuperior: 98,
            rnflInferior: 92,
            macularGCC: 88,
            hasVisualFieldChange: false,
            hasRNFLChange: true,
            newEyeDrops: true,
            eyeDropsDetails: "Started Latanoprost 0.005%",
            notes: "Patient responding well to new medication"
        ),
        GlaucomaMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -15, to: Date()) ?? Date(),
            eye: .OS,
            hasGlaucomaFamilyHistory: true,
            hasLasikSurgery: false,
            iop: 16.2,
            iopTime: Date(),
            meanDefect: -1.8,
            patternStandardDeviation: 1.5,
            rnflOverall: 102,
            rnflSuperior: 105,
            rnflInferior: 99,
            macularGCC: 91,
            hasVisualFieldChange: false,
            hasRNFLChange: false,
            newEyeDrops: false,
            eyeDropsDetails: nil,
            notes: "Stable condition, continue current treatment"
        )
    ]
    
    // Sample Retina Injection Measurements
    static let sampleRetinaInjectionMeasurements: [RetinaInjectionMeasurement] = [
        RetinaInjectionMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date(),
            eye: .OD,
            medication: "Eylea",
            isNewMedication: false,
            vision: "20/25",
            crt: 285.0,
            notes: "Good response to treatment, vision improving",
            reminderDate: Calendar.current.date(byAdding: .day, value: 28, to: Date())
        ),
        RetinaInjectionMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -35, to: Date()) ?? Date(),
            eye: .OD,
            medication: "Eylea",
            isNewMedication: false,
            vision: "20/30",
            crt: 320.0,
            notes: "Previous injection, stable condition"
        )
    ]
    
    // Sample Dry Eye Measurements
    static let sampleDryEyeMeasurements: [DryEyeMeasurement] = [
        DryEyeMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
            eye: .OD,
            osmolarity: 305.0,
            tbut: 8.5,
            schirmer: 12.0,
            osdiScore: 25.0,
            hasBlepharitis: true,
            hasMeibomianGlandDysfunction: true,
            notes: "Moderate dry eye, using artificial tears regularly"
        ),
        DryEyeMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -25, to: Date()) ?? Date(),
            eye: .OS,
            osmolarity: 298.0,
            tbut: 10.2,
            schirmer: 15.0,
            osdiScore: 18.0,
            hasBlepharitis: false,
            hasMeibomianGlandDysfunction: true,
            notes: "Mild symptoms, good response to treatment"
        )
    ]
    
    // Sample Keratoconus Measurements
    static let sampleKeratoconusMeasurements: [KeratoconusMeasurement] = [
        KeratoconusMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -20, to: Date()) ?? Date(),
            eye: .OD,
            k2: 45.2,
            kMax: 47.8,
            thinnestPachymetry: 485,
            thickestEpithelialSpot: 65.0,
            thinnestEpithelialSpot: 45,
            keratoconusRiskScore: 2,
            documentedCylindricalIncrease: true,
            subjectiveVisionLoss: false,
            hasCrossLinking: false,
            notes: "Early stage keratoconus, monitoring progression"
        )
    ]
    
    // Sample Fuchs Dystrophy Measurements
    static let sampleFuchsMeasurements: [FuchsMeasurement] = [
        FuchsMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date(),
            eye: .OD,
            ecd: 2150.0,
            pachymetry: 520,
            score: 1,
            vfuchsQuestionnaire: 15.0,
            notes: "Mild Fuchs dystrophy, good endothelial cell count"
        ),
        FuchsMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .day, value: -45, to: Date()) ?? Date(),
            eye: .OS,
            ecd: 1980.0,
            pachymetry: 545,
            score: 2,
            vfuchsQuestionnaire: 22.0,
            notes: "Moderate progression, considering treatment options"
        )
    ]
    
    // Sample Transplant Measurements
    static let sampleTransplantMeasurements: [TransplantMeasurement] = [
        TransplantMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .month, value: -6, to: Date()) ?? Date(),
            eye: .OD,
            ecd: 2850.0,
            pachymetry: 510,
            iop: 14.5,
            isRegraft: false,
            steroidRegimen: "Prednisolone 1% - 4x daily",
            medicationName: "Prednisolone",
            notes: "Post-transplant 6 months, excellent graft clarity"
        ),
        TransplantMeasurement(
            userId: "sample_user",
            date: Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date(),
            eye: .OD,
            ecd: 2750.0,
            pachymetry: 515,
            iop: 16.0,
            isRegraft: false,
            steroidRegimen: "Prednisolone 1% - 3x daily",
            medicationName: "Prednisolone",
            notes: "Stable graft, reducing steroid frequency"
        )
    ]
}
