//
//  TopicCard.swift
//  DevDen
//
//  Created by Manisha on 05/03/26.
//

import SwiftUI

enum TopicState {
    case completed
    case current
    case locked
}

struct TopicCard: View {
    
    var title: String
    var icon: String
    var state: TopicState
    
    private let shape = RoundedRectangle(cornerRadius: 34, style: .continuous)
    
    var body: some View {
        
        VStack(spacing: 10) {
            
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(iconColor)
            
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(iconColor)
        }
        .frame(width: 120, height: 100)
        
        // Background for completed only
        .background(
            shape.fill(backgroundStyle)
        )
        
        // Native iOS glass
        .glassEffect(.clear.interactive(true), in: shape)
        
        // Border for current topic
        .overlay(
            shape.stroke(
                state == .current
                ? Color.orange
                : Color.white.opacity(0.16),
                lineWidth: state == .current ? 2 : 1
            )
        )
        
        // Locked fade
        .opacity(state == .locked ? 0.35 : 1)
    }
    
    
    // MARK: Icon Color
    
    var iconColor: Color {
        switch state {
        case .completed:
            return .black
        case .current:
            return .white
        case .locked:
            return .white.opacity(0.6)
        }
    }
    
    
    // MARK: Background
    
    var backgroundStyle: AnyShapeStyle {
        
        switch state {
            
        case .completed:
            AnyShapeStyle(
                LinearGradient(
                    colors: [.orange, .orange.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            
        case .current, .locked:
            AnyShapeStyle(Color.clear)
        }
    }
    
    
    // MARK: Border
    
    var borderColor: Color {
        state == .current ? .orange : .clear
    }
}

