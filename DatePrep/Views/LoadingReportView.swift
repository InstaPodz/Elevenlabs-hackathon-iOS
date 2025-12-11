//
//  LoadingReportView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct LoadingReportView: View {
    let dateName: String
    let emotionDescription: String  // Description of facial expressions (placeholder for now)
    let conversation: String        // Two-person conversation record
    let onComplete: (ReportResponse) -> Void
    
    @State private var greetingVisible = false
    @State private var loadingVisible = false
    @State private var dots = ""
    @State private var pulseAnimation = false
    
    private let greetings = [
        "Well done! 🎉",
        "Great practice! ✨",
        "Nice conversation! 💬",
        "You did amazing! 🌟"
    ]
    
    var body: some View {
        ZStack {
            // Vibrant gradient background
            LinearGradient(
                colors: [
                    Color.appPrimary,
                    Color.accentViolet,
                    Color.accentCoral.opacity(0.8)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Decorative circles
            Circle()
                .fill(Color.white.opacity(0.1))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: -100, y: -200)
                .scaleEffect(pulseAnimation ? 1.1 : 0.9)
            
            Circle()
                .fill(Color.accentCoral.opacity(0.2))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .offset(x: 120, y: 300)
                .scaleEffect(pulseAnimation ? 0.9 : 1.1)
            
            VStack(spacing: 32) {
                Spacer()
                
                // Greeting
                if greetingVisible {
                    VStack(spacing: 20) {
                        ZStack {
                            // Glow effect
                            Circle()
                                .fill(Color.accentGold.opacity(0.3))
                                .frame(width: 120, height: 120)
                                .blur(radius: 25)
                                .scaleEffect(pulseAnimation ? 1.1 : 0.9)
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 80))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.accentGold.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color.accentGold.opacity(0.5), radius: 15, x: 0, y: 5)
                        }
                        .transition(.scale.combined(with: .opacity))
                        
                        Text(greetings.randomElement() ?? "Well done!")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
                            .transition(.opacity)
                        
                        Text("Your conversation with \(dateName) is complete")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .transition(.opacity)
                    }
                }
                
                Spacer()
                
                // Loading indicator with enhanced styling
                if loadingVisible {
                    VStack(spacing: 18) {
                        HStack(spacing: 8) {
                            ForEach(0..<3, id: \.self) { index in
                                Circle()
                                    .fill(.white)
                                    .frame(width: 12, height: 12)
                                    .scaleEffect(pulseAnimation ? 1.0 : 0.6)
                                    .animation(
                                        .easeInOut(duration: 0.6)
                                        .repeatForever(autoreverses: true)
                                        .delay(Double(index) * 0.2),
                                        value: pulseAnimation
                                    )
                            }
                        }
                        
                        Text("Analyzing your conversation\(dots)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 20)
                    .background(Color.white.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
                
                Spacer()
            }
            .padding(40)
        }
        .onAppear {
            startAnimations()
            fetchReport()
        }
    }
    
    private func startAnimations() {
        // Start pulse animation
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            pulseAnimation = true
        }
        
        // Show greeting
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            greetingVisible = true
        }
        
        // Show loading after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.easeIn(duration: 0.3)) {
                loadingVisible = true
            }
        }
        
        // Animate dots
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
            dots = dots.count >= 3 ? "" : dots + "."
        }
    }
    
    private func fetchReport() {
        // Log the full data before sending
        print("\n[LoadingReportView] ========== REPORT DEBUG ==========")
        print("[LoadingReportView] Date Name: \(dateName)")
        print("[LoadingReportView] Emotion Description Length: \(emotionDescription.count) characters")
        print("[LoadingReportView] Conversation Length: \(conversation.count) characters")
        print("[LoadingReportView] Conversation Empty: \(conversation.isEmpty)")
        print("[LoadingReportView] -------- EMOTION DESCRIPTION --------")
        print(emotionDescription)
        print("[LoadingReportView] -------- END EMOTION DESCRIPTION --------")
        print("[LoadingReportView] -------- FULL CONVERSATION START --------")
        print(conversation)
        print("[LoadingReportView] -------- FULL CONVERSATION END --------")
        print("[LoadingReportView] ================================================\n")
        
        Task {
            // Minimum display time for the animation
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            let response = await APIService.shared.submitReport(
                emotionDescription: emotionDescription,
                conversation: conversation
            )
            
            await MainActor.run {
                onComplete(response)
            }
        }
    }
}

#Preview {
    LoadingReportView(
        dateName: "Sarah",
        emotionDescription: "User appeared engaged and smiled frequently",
        conversation: "Sarah: Hi! Nice to finally meet you!\nYou: Hey Sarah! Great to meet you too!",
        onComplete: { _ in }
    )
}

