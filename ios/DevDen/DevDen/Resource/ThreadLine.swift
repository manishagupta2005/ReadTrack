//
//  ThreadLine.swift
//  DevDen
//
//  Created by Manisha on 08/03/26.
//

//import SwiftUI
//
//struct ThreadConnector: View {
//    
//    var level: Int
//    
//    var body: some View {
//        
//        GeometryReader { geo in
//            
//            Path { path in
//                
//                let x = CGFloat(level) * 22
//                
//                // vertical line
//                path.move(to: CGPoint(x: x, y: 0))
//                path.addLine(to: CGPoint(x: x, y: geo.size.height))
//                
//                // horizontal connector
//                if level > 0 {
//                    path.move(to: CGPoint(x: x, y: 22))
//                    path.addLine(to: CGPoint(x: x + 16, y: 22))
//                }
//            }
//            .stroke(Color.white.opacity(0.25), lineWidth: 1)
//        }
//    }
//}
