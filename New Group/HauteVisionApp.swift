//
//  HauteVisionApp.swift
//  HauteVision
//
//  Created by romi bonomo on 2025-03-09.
//

//Website Colors:
//  Gray: FAF9FD 
//  Purple: E8DEF5
//  Green: CEFFAE
//  White: FFFFFF
//  DarkGray: EEEEEE
//  Black: 000000
//  DarkPurple: E0D3F1
//  MainBlue: 4437EB

import SwiftUI
import FirebaseCore
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct HauteVisionApp: App {
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // initialize the authentication view model
    @StateObject var viewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
