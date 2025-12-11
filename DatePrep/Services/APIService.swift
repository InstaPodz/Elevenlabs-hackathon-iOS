//
//  APIService.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import Foundation
import UIKit

actor APIService {
    static let shared = APIService()
    
    // MARK: - API Endpoints (from Secrets.swift)
    private let scoutingEndpoint = Secrets.scoutingEndpoint
    private let reportEndpoint = Secrets.reportEndpoint
    
    private init() {}
    
    // MARK: - Scouting API
    /// Request: { "image": "<base64>" }
    /// Response: { "name": str, "background": str, "talking_points": [str] }
    func uploadProfile(image: UIImage) async -> ScoutingResponse {
        print("\n[APIService] ========== SCOUTING REQUEST ==========")
        print("[APIService] Endpoint: \(scoutingEndpoint)")
        print("[APIService] Method: POST")
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("[APIService] ERROR: Failed to convert image to JPEG data")
            print("[APIService] Returning placeholder response")
            return ScoutingResponse.placeholder
        }
        
        let base64Image = imageData.base64EncodedString()
        print("[APIService] Image size: \(imageData.count) bytes")
        print("[APIService] Base64 length: \(base64Image.count) characters")
        
        guard let url = URL(string: scoutingEndpoint) else {
            print("[APIService] ERROR: Invalid URL")
            print("[APIService] Returning placeholder response")
            return ScoutingResponse.placeholder
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Request body: { "image": "<base64 encoded image>" }
        let body: [String: Any] = ["image": base64Image]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        print("[APIService] Request body: { \"image\": \"<base64 image>\" }")
        print("[APIService] Sending request...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("[APIService] ERROR: Invalid HTTP response")
                print("[APIService] Returning placeholder response")
                return ScoutingResponse.placeholder
            }
            
            print("[APIService] Response status: \(httpResponse.statusCode)")
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("[APIService] Response body: \(responseString.prefix(500))...")
            }
            
            guard httpResponse.statusCode == 200 else {
                print("[APIService] ERROR: Non-200 status code")
                print("[APIService] Returning placeholder response")
                return ScoutingResponse.placeholder
            }
            
            let decodedResponse = try JSONDecoder().decode(ScoutingResponse.self, from: data)
            print("[APIService] SUCCESS: Decoded response")
            print("[APIService] - name: \(decodedResponse.name)")
            print("[APIService] - background: \(decodedResponse.background.prefix(100))...")
            print("[APIService] - talking_points: \(decodedResponse.talkingPoints.count) items")
            for (index, point) in decodedResponse.talkingPoints.enumerated() {
                print("[APIService]   [\(index + 1)] \(point.prefix(50))...")
            }
            print("[APIService] ========================================\n")
            return decodedResponse
        } catch {
            print("[APIService] ERROR: \(error.localizedDescription)")
            print("[APIService] Returning placeholder response")
            print("[APIService] Placeholder values:")
            print("[APIService] - name: \(ScoutingResponse.placeholder.name)")
            print("[APIService] - background: \(ScoutingResponse.placeholder.background.prefix(100))...")
            print("[APIService] ========================================\n")
            return ScoutingResponse.placeholder
        }
    }
    
    // MARK: - Report API
    /// Request: { "emotion_description": str, "conversation": str }
    /// Response: { "ratings": dict[str, int], "suggestion": str }
    func submitReport(emotionDescription: String, conversation: String) async -> ReportResponse {
        print("\n[APIService] ========== REPORT REQUEST ==========")
        print("[APIService] Endpoint: \(reportEndpoint)")
        print("[APIService] Method: POST")
        print("[APIService] Emotion description length: \(emotionDescription.count) characters")
        print("[APIService] Conversation length: \(conversation.count) characters")
        print("[APIService] Conversation empty: \(conversation.isEmpty)")
        print("[APIService] -------- EMOTION DESCRIPTION --------")
        print(emotionDescription)
        print("[APIService] -------- END EMOTION DESCRIPTION --------")
        print("[APIService] -------- FULL CONVERSATION --------")
        print(conversation)
        print("[APIService] -------- END CONVERSATION --------")
        
        guard let url = URL(string: reportEndpoint) else {
            print("[APIService] ERROR: Invalid URL")
            print("[APIService] Returning placeholder response")
            return ReportResponse.placeholder
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Request body: { "emotion_description": str, "conversation": str }
        let body: [String: Any] = [
            "emotion_description": emotionDescription,
            "conversation": conversation
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        print("[APIService] Request body keys: emotion_description, conversation")
        print("[APIService] Sending request...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("[APIService] ERROR: Invalid HTTP response")
                print("[APIService] Returning placeholder response")
                return ReportResponse.placeholder
            }
            
            print("[APIService] Response status: \(httpResponse.statusCode)")
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("[APIService] Response body: \(responseString.prefix(500))...")
            }
            
            guard httpResponse.statusCode == 200 else {
                print("[APIService] ERROR: Non-200 status code")
                print("[APIService] Returning placeholder response")
                return ReportResponse.placeholder
            }
            
            let decodedResponse = try JSONDecoder().decode(ReportResponse.self, from: data)
            print("[APIService] SUCCESS: Decoded response")
            print("[APIService] - ratings:")
            print("[APIService]   Active_Listening: \(decodedResponse.ratings.activeListening)")
            print("[APIService]   Humor: \(decodedResponse.ratings.humor)")
            print("[APIService]   Authenticity: \(decodedResponse.ratings.authenticity)")
            print("[APIService]   Conversation_Flow: \(decodedResponse.ratings.conversationFlow)")
            print("[APIService]   Confidence: \(decodedResponse.ratings.confidence)")
            print("[APIService]   Average: \(String(format: "%.1f", decodedResponse.ratings.average))")
            print("[APIService] - suggestion: \(decodedResponse.suggestion.prefix(100))...")
            print("[APIService] ========================================\n")
            return decodedResponse
        } catch {
            print("[APIService] ERROR: \(error.localizedDescription)")
            print("[APIService] Returning placeholder response")
            print("[APIService] Placeholder values:")
            print("[APIService] - ratings: Active_Listening=\(ReportResponse.placeholder.ratings.activeListening), Humor=\(ReportResponse.placeholder.ratings.humor), Authenticity=\(ReportResponse.placeholder.ratings.authenticity), Conversation_Flow=\(ReportResponse.placeholder.ratings.conversationFlow), Confidence=\(ReportResponse.placeholder.ratings.confidence)")
            print("[APIService] - suggestion: \(ReportResponse.placeholder.suggestion.prefix(100))...")
            print("[APIService] ========================================\n")
            return ReportResponse.placeholder
        }
    }
}
