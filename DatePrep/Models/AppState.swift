//
//  AppState.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI
import Observation

@Observable
class AppState {
    var currentScreen: AppScreen = .onboarding
    var profileImage: UIImage?
    var scoutingResponse: ScoutingResponse?
    var reportResponse: ReportResponse?
    var conversationTranscript: String = ""
    var emotionDescription: String = ""  // Placeholder - could be populated by facial expression analysis
    var userName: String = Secrets.defaultUserName
    var userBackground: String = Secrets.defaultUserBackground
    
    func reset() {
        currentScreen = .onboarding
        profileImage = nil
        scoutingResponse = nil
        reportResponse = nil
        conversationTranscript = ""
        emotionDescription = ""
    }
    
    func restartWithSameProfile() {
        currentScreen = .strategy
        reportResponse = nil
        conversationTranscript = ""
        emotionDescription = ""
    }
}

enum AppScreen {
    case onboarding
    case profileUpload
    case strategy
    case conversation
    case loadingReport
    case report
}

