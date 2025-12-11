//
//  ReportView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct ReportView: View {
    let reportResponse: ReportResponse
    let dateName: String
    let onPracticeAgain: () -> Void
    let onNewProfile: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Vibrant background
                LinearGradient.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header - enhanced with gradient
                    VStack(spacing: 6) {
                        Text("Your Report")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.appSecondary, Color.appPrimary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.successGreen)
                                .frame(width: 8, height: 8)
                            Text("Conversation with \(dateName)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.appSecondary.opacity(0.6))
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    
                    // Scrollable content
                    ScrollView {
                        VStack(spacing: 16) {
                            // Overall Score - enhanced cards with gradients
                            HStack(spacing: 12) {
                                ScoreCard(value: String(format: "%.1f", reportResponse.ratings.average), label: "Average", color: .accentCoral)
                                ScoreCard(value: "5", label: "Categories", color: .accentViolet)
                            }
                            .padding(.horizontal, 20)
                            .opacity(showContent ? 1 : 0)
                            .offset(y: showContent ? 0 : 20)
                            
                            // Radar Chart - enhanced styling
                            VStack(spacing: 14) {
                                HStack(spacing: 10) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.appPrimary.opacity(0.15))
                                            .frame(width: 32, height: 32)
                                        Image(systemName: "chart.pie.fill")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(Color.appPrimary)
                                    }
                                    Text("Performance")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(Color.appSecondary)
                                    Spacer()
                                }
                                
                                RadarChartView(ratings: reportResponse.ratings.asDictionary)
                                    .frame(height: 220)
                            }
                            .padding(18)
                            .background(
                                LinearGradient(
                                    colors: [Color.appPrimary.opacity(0.06), Color.accentViolet.opacity(0.03)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(Color.appPrimary.opacity(0.1), lineWidth: 1)
                            )
                            .padding(.horizontal, 20)
                            .opacity(showContent ? 1 : 0)
                            .offset(y: showContent ? 0 : 20)
                            
                            // Suggestions - warm gradient styling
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
                                    Text("Tips for Improvement")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(Color.appSecondary)
                                    Spacer()
                                }
                                
                                Text(reportResponse.suggestion)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Color.appSecondary.opacity(0.85))
                                    .lineSpacing(5)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                LinearGradient(
                                    colors: [Color.accentGold.opacity(0.12), Color.accentCoral.opacity(0.06)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(Color.accentGold.opacity(0.15), lineWidth: 1)
                            )
                            .padding(.horizontal, 20)
                            .opacity(showContent ? 1 : 0)
                            .offset(y: showContent ? 0 : 20)
                        }
                        .padding(.bottom, 140) // Space for buttons
                    }
                    
                    // Bottom CTAs - always visible with enhanced styling
                    VStack(spacing: 10) {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.clear, Color.appSecondary.opacity(0.05)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 1)
                        
                        PrimaryButton("Practice Again", icon: "arrow.counterclockwise") {
                            onPracticeAgain()
                        }
                        .padding(.horizontal, 24)
                        
                        SecondaryButton("Try Another Profile", icon: "photo.badge.plus") {
                            onNewProfile()
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, geometry.safeAreaInsets.bottom > 0 ? 8 : 16)
                    .background(Color.appBackground.opacity(0.95))
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                showContent = true
            }
        }
    }
}

struct ScoreCard: View {
    let value: String
    let label: String
    var color: Color = .appPrimary
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.appSecondary.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            LinearGradient(
                colors: [color.opacity(0.12), color.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
}

#Preview {
    ReportView(
        reportResponse: .placeholder,
        dateName: "Sarah",
        onPracticeAgain: {},
        onNewProfile: {}
    )
}
