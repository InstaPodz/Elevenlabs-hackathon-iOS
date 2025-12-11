//
//  OnboardingView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct OnboardingView: View {
    let onStart: () -> Void
    
    @State private var animate = false
    @State private var iconPulse = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Rich background gradient
                LinearGradient.backgroundGradient
                    .ignoresSafeArea()
                
                // Decorative animated circles
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.appPrimary.opacity(0.15), Color.appPrimary.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 180
                        )
                    )
                    .frame(width: 360, height: 360)
                    .offset(x: -120, y: -80)
                    .scaleEffect(animate ? 1.15 : 0.85)
                
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.accentCoral.opacity(0.12), Color.accentCoral.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .offset(x: geometry.size.width - 80, y: 100)
                    .scaleEffect(animate ? 0.9 : 1.1)
                
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.accentViolet.opacity(0.1), Color.accentViolet.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 120
                        )
                    )
                    .frame(width: 240, height: 240)
                    .offset(x: 60, y: geometry.size.height - 250)
                    .scaleEffect(animate ? 1.1 : 0.9)
                
                VStack(spacing: 0) {
                    // Top content
                    VStack(spacing: 0) {
                        Spacer(minLength: 20)
                        
                        // App Icon with glow
                        ZStack {
                            // Outer glow
                            Circle()
                                .fill(Color.accentCoral.opacity(0.2))
                                .frame(width: 130, height: 130)
                                .blur(radius: 25)
                                .scaleEffect(iconPulse ? 1.1 : 0.9)
                            
                            Circle()
                                .fill(LinearGradient.primaryGradient)
                                .frame(width: 100, height: 100)
                                .shadow(color: Color.appPrimary.opacity(0.5), radius: 20, x: 0, y: 10)
                            
                            Image(systemName: "heart.text.square.fill")
                                .font(.system(size: 44, weight: .medium))
                                .foregroundStyle(.white)
                                .symbolEffect(.pulse, options: .speed(0.3))
                        }
                        .scaleEffect(animate ? 1 : 0.95)
                        .padding(.bottom, 24)
                        
                        // App Name with gradient
                        Text("DatePrep")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.appSecondary, Color.appPrimary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .padding(.bottom, 8)
                        
                        // Tagline
                        Text("Preply for Dating")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Color.accentCoral)
                        
                        Spacer(minLength: 20)
                    }
                    .frame(maxHeight: geometry.size.height * 0.5)
                    
                    // Features with icons
                    VStack(spacing: 14) {
                        FeatureRow(icon: "person.crop.circle.badge.checkmark", text: "Upload your date's profile", color: .appPrimary)
                        FeatureRow(icon: "brain.head.profile", text: "Get AI-powered insights", color: .accentViolet)
                        FeatureRow(icon: "video.fill", text: "Practice with realistic conversations", color: .accentCoral)
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer(minLength: 24)
                    
                    // CTA Button - Always visible
                    PrimaryButton("Let's Practice", icon: "heart.fill") {
                        onStart()
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                    
                    // Safe area padding
                    Color.clear.frame(height: geometry.safeAreaInsets.bottom > 0 ? 0 : 16)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                animate = true
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                iconPulse = true
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    var color: Color = .appPrimary
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)
            }
            
            Text(text)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.appSecondary.opacity(0.85))
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(onStart: {})
}
