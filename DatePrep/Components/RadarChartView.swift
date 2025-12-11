//
//  RadarChartView.swift
//  DatePrep
//
//  Created by Ansen Huang on 2025/12/11.
//

import SwiftUI

struct RadarChartView: View {
    let ratings: [String: Int]
    let maxValue: Int = 5
    
    private var categories: [String] {
        Array(ratings.keys).sorted()
    }
    
    private var values: [Int] {
        categories.map { ratings[$0] ?? 0 }
    }
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = size / 2 - 40
            
            ZStack {
                // Background grid with gradient coloring
                ForEach(1...maxValue, id: \.self) { level in
                    RadarPolygon(
                        sides: categories.count,
                        radius: radius * CGFloat(level) / CGFloat(maxValue),
                        center: center
                    )
                    .stroke(
                        Color.appPrimary.opacity(0.08 + Double(level) * 0.02),
                        lineWidth: 1
                    )
                }
                
                // Axis lines with gradient
                ForEach(0..<categories.count, id: \.self) { index in
                    let angle = angleForIndex(index, total: categories.count)
                    Path { path in
                        path.move(to: center)
                        path.addLine(to: pointOnCircle(center: center, radius: radius, angle: angle))
                    }
                    .stroke(Color.appPrimary.opacity(0.15), lineWidth: 1)
                }
                
                // Data polygon with vibrant gradient fill
                if categories.count >= 3 {
                    RadarDataPolygon(
                        values: values.map { CGFloat($0) / CGFloat(maxValue) },
                        radius: radius,
                        center: center
                    )
                    .fill(
                        LinearGradient(
                            colors: [Color.accentCoral.opacity(0.35), Color.accentViolet.opacity(0.25)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    
                    RadarDataPolygon(
                        values: values.map { CGFloat($0) / CGFloat(maxValue) },
                        radius: radius,
                        center: center
                    )
                    .stroke(
                        LinearGradient(
                            colors: [Color.accentCoral, Color.accentViolet],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.5
                    )
                    
                    // Data points with glow
                    ForEach(0..<categories.count, id: \.self) { index in
                        let value = CGFloat(values[index]) / CGFloat(maxValue)
                        let angle = angleForIndex(index, total: categories.count)
                        let point = pointOnCircle(center: center, radius: radius * value, angle: angle)
                        
                        ZStack {
                            Circle()
                                .fill(Color.accentCoral.opacity(0.3))
                                .frame(width: 16, height: 16)
                                .blur(radius: 3)
                            
                            Circle()
                                .fill(Color.accentCoral)
                                .frame(width: 10, height: 10)
                                .overlay(
                                    Circle()
                                        .fill(Color.white.opacity(0.4))
                                        .frame(width: 4, height: 4)
                                        .offset(x: -1, y: -1)
                                )
                        }
                        .position(point)
                    }
                }
                
                // Labels with enhanced styling
                ForEach(0..<categories.count, id: \.self) { index in
                    let angle = angleForIndex(index, total: categories.count)
                    let labelRadius = radius + 30
                    let point = pointOnCircle(center: center, radius: labelRadius, angle: angle)
                    
                    VStack(spacing: 2) {
                        Text(categories[index])
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.appSecondary.opacity(0.8))
                        Text("\(values[index])")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.accentCoral)
                    }
                    .multilineTextAlignment(.center)
                    .frame(width: 80)
                    .position(point)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
    
    private func angleForIndex(_ index: Int, total: Int) -> Double {
        let startAngle = -Double.pi / 2 // Start from top
        return startAngle + (2 * Double.pi * Double(index) / Double(total))
    }
    
    private func pointOnCircle(center: CGPoint, radius: CGFloat, angle: Double) -> CGPoint {
        CGPoint(
            x: center.x + radius * CGFloat(cos(angle)),
            y: center.y + radius * CGFloat(sin(angle))
        )
    }
}

struct RadarPolygon: Shape {
    let sides: Int
    let radius: CGFloat
    let center: CGPoint
    
    func path(in rect: CGRect) -> Path {
        guard sides >= 3 else { return Path() }
        
        var path = Path()
        let startAngle = -Double.pi / 2
        
        for i in 0...sides {
            let angle = startAngle + (2 * Double.pi * Double(i) / Double(sides))
            let point = CGPoint(
                x: center.x + radius * CGFloat(cos(angle)),
                y: center.y + radius * CGFloat(sin(angle))
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        
        path.closeSubpath()
        return path
    }
}

struct RadarDataPolygon: Shape {
    let values: [CGFloat]
    let radius: CGFloat
    let center: CGPoint
    
    func path(in rect: CGRect) -> Path {
        guard values.count >= 3 else { return Path() }
        
        var path = Path()
        let startAngle = -Double.pi / 2
        
        for i in 0...values.count {
            let index = i % values.count
            let angle = startAngle + (2 * Double.pi * Double(index) / Double(values.count))
            let r = radius * values[index]
            let point = CGPoint(
                x: center.x + r * CGFloat(cos(angle)),
                y: center.y + r * CGFloat(sin(angle))
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        
        path.closeSubpath()
        return path
    }
}

#Preview {
    RadarChartView(ratings: [
        "Conversation Flow": 4,
        "Active Listening": 3,
        "Humor": 4,
        "Confidence": 3,
        "Authenticity": 5
    ])
    .frame(width: 300, height: 300)
    .padding()
}

