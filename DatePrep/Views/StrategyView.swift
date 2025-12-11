//
//  StrategyView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct StrategyView: View {
    let scoutingResponse: ScoutingResponse
    let onStartConversation: () -> Void
    let onBack: () -> Void
    
    @State private var animate = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Vibrant background
                LinearGradient.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Navigation bar
                    HStack {
                        Button(action: onBack) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.appSecondary)
                                .frame(width: 44, height: 44)
                        }
                        Spacer()
                        Text("First Date Strategy")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color.appSecondary)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 12)
                    
                    // Scrollable content
                    ScrollView {
                        VStack(spacing: 20) {
                            // Date profile card - enhanced
                            HStack(spacing: 16) {
                                ZStack {
                                    // Glow effect
                                    Circle()
                                        .fill(Color.accentCoral.opacity(0.2))
                                        .frame(width: 75, height: 75)
                                        .blur(radius: 12)
                                        .scaleEffect(animate ? 1.05 : 0.95)
                                    
                                    Circle()
                                        .fill(LinearGradient.coralGradient)
                                        .frame(width: 60, height: 60)
                                        .shadow(color: Color.accentCoral.opacity(0.4), radius: 8, x: 0, y: 4)
                                    
                                    Text(String(scoutingResponse.name.prefix(1)))
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(scoutingResponse.name)
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundStyle(Color.appSecondary)
                                    HStack(spacing: 4) {
                                        Circle()
                                            .fill(Color.successGreen)
                                            .frame(width: 8, height: 8)
                                        Text("Ready to meet")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundStyle(Color.appSecondary.opacity(0.6))
                                    }
                                }
                                
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            
                            // Background section
                            InfoSection(
                                icon: "person.text.rectangle.fill",
                                title: "About \(scoutingResponse.name)",
                                content: scoutingResponse.background,
                                accentColor: .appPrimary
                            )
                            
                            // Talking points section
                            InfoSection(
                                icon: "bubble.left.and.text.bubble.right.fill",
                                title: "Conversation Starters",
                                content: scoutingResponse.formattedTalkingPoints,
                                accentColor: .accentViolet
                            )
                            
                            // Tips - enhanced with warm gradient
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 10) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.accentGold.opacity(0.2))
                                            .frame(width: 32, height: 32)
                                        Image(systemName: "lightbulb.fill")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(Color.accentGold)
                                    }
                                    Text("Pro Tips")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(Color.appSecondary)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    TipRow(text: "Be genuinely curious", icon: "heart.fill")
                                    TipRow(text: "Share your own stories", icon: "text.bubble.fill")
                                    TipRow(text: "Keep energy light", icon: "sparkles")
                                    TipRow(text: "Listen more than talk", icon: "ear.fill")
                                }
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                LinearGradient(
                                    colors: [Color.accentGold.opacity(0.1), Color.accentCoral.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.accentGold.opacity(0.2), lineWidth: 1)
                            )
                            .padding(.horizontal, 20)
                        }
                        .padding(.bottom, 100) // Space for bottom button
                    }
                    
                    // Bottom CTA - always visible with enhanced styling
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.clear, Color.appSecondary.opacity(0.05)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 1)
                        
                        PrimaryButton("Start Conversation", icon: "video.fill") {
                            onStartConversation()
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        .padding(.bottom, geometry.safeAreaInsets.bottom > 0 ? 8 : 16)
                    }
                    .background(Color.appBackground.opacity(0.95))
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

struct InfoSection: View {
    let icon: String
    let title: String
    let content: String
    var accentColor: Color = .appPrimary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(accentColor)
                }
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.appSecondary)
            }
            
            Text(content)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.appSecondary.opacity(0.8))
                .lineSpacing(4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [accentColor.opacity(0.06), accentColor.opacity(0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(accentColor.opacity(0.12), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
}

struct TipRow: View {
    let text: String
    var icon: String = "checkmark.circle.fill"
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.accentGold)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.appSecondary.opacity(0.85))
        }
    }
}

#Preview {
    StrategyView(
        scoutingResponse: .placeholder,
        onStartConversation: {},
        onBack: {}
    )
}
