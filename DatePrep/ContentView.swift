//
//  ContentView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct ContentView: View {
    @State private var appState = AppState()
    
    var body: some View {
        ZStack {
            switch appState.currentScreen {
            case .onboarding:
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        appState.currentScreen = .profileUpload
                    }
                }
                .transition(.opacity)
                
            case .profileUpload:
                ProfileUploadView(
                    appState: appState,
                    onComplete: { response in
                        appState.scoutingResponse = response
                        withAnimation(.easeInOut(duration: 0.3)) {
                            appState.currentScreen = .strategy
                        }
                    },
                    onBack: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            appState.currentScreen = .onboarding
                        }
                    }
                )
                .transition(.opacity)
                
            case .strategy:
                if let scoutingResponse = appState.scoutingResponse {
                    StrategyView(
                        scoutingResponse: scoutingResponse,
                        onStartConversation: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.currentScreen = .conversation
                            }
                        },
                        onBack: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.currentScreen = .profileUpload
                            }
                        }
                    )
                    .transition(.opacity)
                }
                
            case .conversation:
                if let scoutingResponse = appState.scoutingResponse {
                    ConversationView(
                        scoutingResponse: scoutingResponse,
                        userName: appState.userName,
                        userBackground: appState.userBackground,
                        onTimeUp: { transcript in
                            appState.conversationTranscript = transcript
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.currentScreen = .loadingReport
                            }
                        },
                        onEnd: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.currentScreen = .strategy
                            }
                        }
                    )
                    .transition(.opacity)
                }
                
            case .loadingReport:
                if let scoutingResponse = appState.scoutingResponse {
                    LoadingReportView(
                        dateName: scoutingResponse.name,
                        emotionDescription: appState.emotionDescription,
                        conversation: appState.conversationTranscript,
                        onComplete: { response in
                            appState.reportResponse = response
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.currentScreen = .report
                            }
                        }
                    )
                    .transition(.opacity)
                }
                
            case .report:
                if let reportResponse = appState.reportResponse,
                   let scoutingResponse = appState.scoutingResponse {
                    ReportView(
                        reportResponse: reportResponse,
                        dateName: scoutingResponse.name,
                        onPracticeAgain: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.restartWithSameProfile()
                            }
                        },
                        onNewProfile: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                appState.reset()
                            }
                        }
                    )
                    .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.currentScreen)
    }
}

#Preview {
    ContentView()
}
