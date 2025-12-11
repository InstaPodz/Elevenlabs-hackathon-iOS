//
//  AppColors.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

extension Color {
    // Core colors
    static let appPrimary = Color(hex: "4650B1")       // Deep Blue-Purple
    static let appSecondary = Color(hex: "1A1A2E")    // Dark navy for readable text
    static let appBackground = Color.white            // Pure white background
    
    // Vibrant accent colors
    static let accentCoral = Color(hex: "FF6B8A")     // Energetic coral-pink
    static let accentTeal = Color(hex: "00D9C0")      // Fresh teal
    static let accentGold = Color(hex: "FFB347")      // Warm amber
    static let accentViolet = Color(hex: "7C5CE0")    // Lighter purple
    
    // Gradient endpoints
    static let gradientStart = Color(hex: "4650B1")   // Primary
    static let gradientEnd = Color(hex: "7C5CE0")     // Lighter violet
    static let gradientCoral = Color(hex: "FF8FA3")   // Softer coral
    
    // Success/Status colors
    static let successGreen = Color(hex: "00D9A0")
    static let warningOrange = Color(hex: "FF9F43")
    static let errorRed = Color(hex: "FF6B6B")
}

// MARK: - Gradients
extension LinearGradient {
    static let primaryGradient = LinearGradient(
        colors: [Color.appPrimary, Color.accentViolet],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let coralGradient = LinearGradient(
        colors: [Color.accentCoral, Color.gradientCoral],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let warmGradient = LinearGradient(
        colors: [Color.accentGold, Color.accentCoral],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let backgroundGradient = LinearGradient(
        colors: [Color.white, Color.white],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let darkGradient = LinearGradient(
        colors: [
            Color(hex: "1A1B2E"),
            Color(hex: "2D2E4A")
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

