//
//  TimerDisplayView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct TimerDisplayView: View {
    let remainingSeconds: Int
    
    private var minutes: Int {
        remainingSeconds / 60
    }
    
    private var seconds: Int {
        remainingSeconds % 60
    }
    
    private var timeString: String {
        String(format: "%d:%02d", minutes, seconds)
    }
    
    private var isLowTime: Bool {
        remainingSeconds <= 30
    }
    
    private var isCritical: Bool {
        remainingSeconds <= 10
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isCritical ? "clock.badge.exclamationmark.fill" : "clock.fill")
                .font(.system(size: 14, weight: .semibold))
                .symbolEffect(.pulse, options: .speed(2), isActive: isCritical)
            Text(timeString)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
        }
        .foregroundStyle(isLowTime ? (isCritical ? Color.errorRed : Color.accentGold) : .white)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(
                    isLowTime
                        ? (isCritical ? Color.errorRed.opacity(0.25) : Color.accentGold.opacity(0.2))
                        : Color.black.opacity(0.5)
                )
        )
        .overlay(
            Capsule()
                .stroke(
                    isLowTime
                        ? (isCritical ? Color.errorRed.opacity(0.5) : Color.accentGold.opacity(0.3))
                        : Color.clear,
                    lineWidth: 1.5
                )
        )
        .animation(.easeInOut(duration: 0.3), value: isLowTime)
        .animation(.easeInOut(duration: 0.3), value: isCritical)
    }
}

#Preview {
    ZStack {
        Color.black
        VStack(spacing: 20) {
            TimerDisplayView(remainingSeconds: 300)
            TimerDisplayView(remainingSeconds: 65)
            TimerDisplayView(remainingSeconds: 30)
            TimerDisplayView(remainingSeconds: 10)
        }
    }
}

