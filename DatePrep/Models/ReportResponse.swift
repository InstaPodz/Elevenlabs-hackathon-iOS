//
//  ReportResponse.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import Foundation

struct RatingResponse: Codable {
    let activeListening: Int
    let humor: Int
    let authenticity: Int
    let conversationFlow: Int
    let confidence: Int
    
    enum CodingKeys: String, CodingKey {
        case activeListening = "Active_Listening"
        case humor = "Humor"
        case authenticity = "Authenticity"
        case conversationFlow = "Conversation_Flow"
        case confidence = "Confidence"
    }
    
    /// Convert to dictionary for RadarChartView compatibility
    var asDictionary: [String: Int] {
        [
            "Active Listening": activeListening,
            "Humor": humor,
            "Authenticity": authenticity,
            "Conversation Flow": conversationFlow,
            "Confidence": confidence
        ]
    }
    
    /// Calculate average rating
    var average: Double {
        Double(activeListening + humor + authenticity + conversationFlow + confidence) / 5.0
    }
    
    static let placeholder = RatingResponse(
        activeListening: 3,
        humor: 4,
        authenticity: 5,
        conversationFlow: 4,
        confidence: 3
    )
}

struct ReportResponse: Codable {
    let ratings: RatingResponse
    let suggestion: String
    
    static let placeholder = ReportResponse(
        ratings: .placeholder,
        suggestion: "Great job maintaining a natural conversation flow! You showed genuine interest in Sarah's hobbies. Here are some tips for improvement:\n\n1. Try asking more follow-up questions to show deeper engagement\n2. Share more personal stories to build connection\n3. Work on balancing talking and listening - aim for 50/50\n4. Don't be afraid to use humor to lighten the mood\n5. Practice transitioning between topics more smoothly"
    )
}

