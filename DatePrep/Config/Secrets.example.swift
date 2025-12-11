//
//  Secrets.example.swift
//  DatePrep
//
//  📋 TEMPLATE FILE - Copy this to Secrets.swift and fill in your values
//  
//  Setup:
//  1. Copy this file: cp Secrets.example.swift Secrets.swift
//  2. Fill in your API keys and endpoints
//  3. Secrets.swift is gitignored and won't be committed
//

import Foundation

enum Secrets {
    // MARK: - API Endpoints
    // Your backend server URL
    static let apiBaseURL = "http://localhost:8000"
    static let scoutingEndpoint = "\(apiBaseURL)/scouting"
    static let reportEndpoint = "\(apiBaseURL)/report"
    
    // MARK: - Anam AI Configuration
    // Get your API key from https://www.anam.ai/
    static let anamAPIKey = "YOUR_ANAM_API_KEY_HERE"
    static let anamAvatarId = "YOUR_AVATAR_ID"
    static let anamVoiceId = "YOUR_VOICE_ID"
    static let anamLlmId = "YOUR_LLM_ID"
    
    // MARK: - User Configuration
    static let defaultUserName = "Your Name"
    static let defaultUserBackground = "A friendly person looking to practice conversation skills"
}

