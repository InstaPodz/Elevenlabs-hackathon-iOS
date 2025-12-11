//
//  ScoutingResponse.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import Foundation

struct ScoutingResponse: Codable {
    let name: String
    let background: String
    let talkingPoints: [String]
    
    enum CodingKeys: String, CodingKey {
        case name
        case background
        case talkingPoints = "talking_points"
    }
    
    /// Convenience property to get talking points as formatted string
    var formattedTalkingPoints: String {
        talkingPoints.map { "• \($0)" }.joined(separator: "\n")
    }
    
    static let placeholder = ScoutingResponse(
        name: "Sarah",
        background: "Sarah is a 28-year-old graphic designer who loves hiking, photography, and trying new coffee shops. She grew up in Portland and moved to San Francisco for work. She has a golden retriever named Max and enjoys weekend farmers markets. She's looking for someone who shares her love for outdoor adventures and creative pursuits.",
        talkingPoints: [
            "Ask about her favorite hiking trails in the Bay Area",
            "Discuss photography - she posts a lot of landscape shots",
            "Her dog Max seems to be a big part of her life",
            "She mentioned loving a specific coffee shop - great conversation opener",
            "She recently traveled to Japan - ask about her experience"
        ]
    )
}

