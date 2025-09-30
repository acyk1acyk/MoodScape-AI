//
//  MoodScapeApp.swift
//  MoodScape
//
//  Created by Anne  on 25/9/2025.
//

import SwiftUI
import RevenueCat

@main
struct MoodScapeApp: App {
    @StateObject private var appSettings = AppSettings.shared
    @StateObject private var localizationService = LocalizationService.shared
    
    init() {
        print("🚀 MoodScape AI starting up in SUBMISSION MODE...")
        
        // SUBMISSION MODE: Disable RevenueCat to avoid any API issues
        print("🚀 SUBMISSION MODE: RevenueCat disabled for fast startup")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(RevenueCatService.shared)
                .environmentObject(appSettings)
                .environmentObject(localizationService)
                .preferredColorScheme(appSettings.colorScheme)
        }
    }
}
