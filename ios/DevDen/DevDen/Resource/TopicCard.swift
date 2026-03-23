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
                .font(.system(size: 25, weight: .bold))
                .foregroundColor(iconColor)
            
            Text(title)
                
                .font(.title2)
                .fontWeight(Font.Weight.bold)
                .foregroundColor(iconColor)
        }
        .frame(width: 170, height: 150)
        
        .background(
            shape.fill(backgroundStyle)
        )
        
        .glassEffect(.regular.interactive(true), in: shape)
        
        .overlay(
            shape.stroke(
                state == .current
                ? Color.orange
                : Color.white.opacity(0.22),
                lineWidth: state == .current ? 2 : 1
            )
            
        )
        .overlay(
            shape
                .fill(Color.black.opacity(0.5))
                .opacity(state == .locked ? 0.35 : 0)
        )
    }
    
    private var iconColor: Color {
        switch state {
        case .completed:
            return .black
        case .current:
            return .primary
        case .locked:
            return .secondary
        }
    }
    
    private var backgroundStyle: AnyShapeStyle {
        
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
}

