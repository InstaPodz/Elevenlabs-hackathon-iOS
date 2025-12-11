//
//  ConversationView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct ConversationView: View {
    let scoutingResponse: ScoutingResponse
    let userName: String
    let userBackground: String
    let onTimeUp: (String) -> Void
    let onEnd: () -> Void
    
    @State private var durationSeconds: Double = 300 // 5 minutes default
    @State private var hasStarted = false
    @State private var isLoading = false // Loading state after tapping start
    @State private var remainingSeconds: Int = 300
    @State private var timer: Timer?
    @State private var showEndConfirmation = false
    
    @State private var transcript = ""
    @State private var isConnected = false
    @State private var errorMessage: String?
    @State private var timerStarted = false
    
    // Timer options in seconds
    private let timerOptions: [(label: String, seconds: Int)] = [
        ("30s", 30),
        ("1m", 60),
        ("2m", 120),
        ("3m", 180),
        ("5m", 300),
        ("10m", 600)
    ]
    
    @State private var selectedTimerIndex = 4 // Default to 5 minutes
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if !hasStarted && !isLoading {
                setupView
            } else if isLoading && !hasStarted {
                loadingView
            } else {
                conversationView
            }
        }
        .onDisappear {
            cleanup()
        }
        .alert("End Conversation?", isPresented: $showEndConfirmation) {
            Button("Continue", role: .cancel) {}
            Button("End Now", role: .destructive) {
                endConversation()
            }
        } message: {
            Text("Your progress will be saved and you'll receive feedback.")
        }
    }
    
    // MARK: - Setup View
    private var setupView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Header with animated avatar
            VStack(spacing: 16) {
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Color.accentCoral.opacity(0.15))
                        .frame(width: 130, height: 130)
                        .blur(radius: 20)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.accentCoral.opacity(0.3), Color.accentViolet.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Text(String(scoutingResponse.name.prefix(1)))
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(Color.accentCoral)
                }
                
                Text("Ready to meet \(scoutingResponse.name)?")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                
                Text("Set your practice duration")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
            }
            
            // Duration picker with enhanced styling
            VStack(spacing: 16) {
                Text(timerOptions[selectedTimerIndex].label)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCoral, Color.accentGold],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                // Timer option buttons with gradient selection
                HStack(spacing: 10) {
                    ForEach(0..<timerOptions.count, id: \.self) { index in
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedTimerIndex = index
                            }
                        }) {
                            Text(timerOptions[index].label)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(selectedTimerIndex == index ? .white : .white.opacity(0.5))
                                .frame(width: 48, height: 40)
                                .background(
                                    selectedTimerIndex == index
                                        ? LinearGradient.coralGradient
                                        : LinearGradient(colors: [Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .shadow(color: selectedTimerIndex == index ? Color.accentCoral.opacity(0.4) : .clear, radius: 8, x: 0, y: 4)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // Tips with gradient border
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.accentTeal.opacity(0.2))
                            .frame(width: 28, height: 28)
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.accentTeal)
                    }
                    Text("Before you start")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
                
                Text("• Speak naturally, like you would on a real date\n• \(scoutingResponse.name) will respond with video and voice\n• Timer starts when video connects")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
                    .lineSpacing(4)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [Color.accentTeal.opacity(0.3), Color.accentViolet.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .padding(.horizontal, 24)
            
            // Start button with coral gradient
            PrimaryButton("Start Conversation", icon: "video.fill") {
                startConversation()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
            
            // Back button
            Button(action: onEnd) {
                Text("Go Back")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.bottom, 32)
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Animated loading with vibrant colors
            ZStack {
                // Pulsing circles with gradient colors
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.accentCoral.opacity(0.4), Color.accentViolet.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 100 + CGFloat(index) * 40, height: 100 + CGFloat(index) * 40)
                        .scaleEffect(isLoading ? 1.2 : 0.8)
                        .opacity(isLoading ? 0 : 1)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: false)
                            .delay(Double(index) * 0.3),
                            value: isLoading
                        )
                }
                
                // Center avatar with coral accent
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.accentCoral.opacity(0.25), Color.accentViolet.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Text(String(scoutingResponse.name.prefix(1)))
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(Color.accentCoral)
            }
            
            VStack(spacing: 12) {
                Text("Connecting to \(scoutingResponse.name)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                
                HStack(spacing: 8) {
                    ProgressView()
                        .tint(Color.accentCoral)
                    Text("Preparing video stream...")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            
            Spacer()
            
            // Cancel button
            Button(action: {
                isLoading = false
            }) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.bottom, 50)
        }
        .onAppear {
            // Transition to conversation view after short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                hasStarted = true
            }
        }
    }
    
    // MARK: - Conversation View
    private var conversationView: some View {
        ZStack {
            // Anam Video (Full screen)
            AnamWebView(
                dateName: scoutingResponse.name,
                dateBackground: scoutingResponse.background,
                userName: userName,
                userBackground: userBackground,
                onTranscriptUpdate: { newTranscript in
                    transcript = newTranscript
                    print("[ConversationView] Transcript updated: \(newTranscript.prefix(100))...")
                },
                onConnectionEstablished: {
                    print("[ConversationView] Video connected - starting timer")
                    isConnected = true
                    isLoading = false
                    startTimer()
                },
                onError: { error in
                    print("[ConversationView] Error: \(error)")
                    errorMessage = error
                }
            )
            .ignoresSafeArea()
            
            // Overlay UI
            VStack {
                // Top bar
                HStack {
                    Button(action: { showEndConfirmation = true }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    // Timer - show waiting state if not connected
                    if timerStarted {
                        TimerDisplayView(remainingSeconds: remainingSeconds)
                    } else {
                        HStack(spacing: 6) {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.8)
                            Text("Connecting...")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.5))
                        .clipShape(Capsule())
                    }
                    
                    Spacer()
                    
                    // Connection status
                    HStack(spacing: 6) {
                        Circle()
                            .fill(isConnected ? Color.green : Color.orange)
                            .frame(width: 8, height: 8)
                        Text(isConnected ? "Live" : "...")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Capsule())
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                Spacer()
                
                // Bottom section
                VStack(spacing: 16) {
                    // Date name
                    HStack(spacing: 8) {
                        Circle()
                            .fill(isConnected ? Color.green : Color.orange)
                            .frame(width: 8, height: 8)
                        Text(isConnected ? "Speaking with \(scoutingResponse.name)" : "Connecting to \(scoutingResponse.name)...")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Capsule())
                    
                    // End call button
                    Button(action: { showEndConfirmation = true }) {
                        Image(systemName: "phone.down.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.white)
                            .frame(width: 70, height: 70)
                            .background(Color.red)
                            .clipShape(Circle())
                    }
                    .padding(.bottom, 32)
                }
            }
            
            // User camera preview (bottom left corner)
            VStack {
                Spacer()
                HStack {
                    UserCameraView()
                    Spacer()
                }
            }
            .padding(.leading, 16)
            .padding(.bottom, 40)
            
            // Error overlay
            if let error = errorMessage {
                VStack {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.orange)
                        Text("Connection Issue")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(error)
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                        
                        Button(action: { errorMessage = nil }) {
                            Text("Dismiss")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.appPrimary)
                        }
                        .padding(.top, 8)
                    }
                    .padding(24)
                    .background(Color.black.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(40)
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Actions
    
    private func startConversation() {
        print("[ConversationView] Start button tapped")
        remainingSeconds = timerOptions[selectedTimerIndex].seconds
        timerStarted = false
        isLoading = true
        print("[ConversationView] Loading started, timer set to \(remainingSeconds) seconds")
    }
    
    private func startTimer() {
        guard !timerStarted else { return }
        timerStarted = true
        print("[ConversationView] Timer started: \(remainingSeconds) seconds")
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                print("[ConversationView] Timer ended - finishing conversation")
                endConversation()
            }
        }
    }
    
    private func endConversation() {
        print("\n[ConversationView] ========== ENDING CONVERSATION ==========")
        print("[ConversationView] Transcript Length: \(transcript.count) characters")
        print("[ConversationView] Transcript Empty: \(transcript.isEmpty)")
        print("[ConversationView] -------- FINAL TRANSCRIPT START --------")
        print(transcript)
        print("[ConversationView] -------- FINAL TRANSCRIPT END --------")
        print("[ConversationView] Passing transcript to report...")
        print("[ConversationView] ================================================\n")
        cleanup()
        onTimeUp(transcript)
    }
    
    private func cleanup() {
        timer?.invalidate()
        timer = nil
    }
}

#Preview {
    ConversationView(
        scoutingResponse: .placeholder,
        userName: "User",
        userBackground: "A friendly person looking to practice",
        onTimeUp: { _ in },
        onEnd: {}
    )
}
