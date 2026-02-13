//
//  CanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 10/02/26.
//

import SwiftUI

struct CanvasView: View {
    @State private var isTopBarCheckVisible = false
    @State private var offset = CGSize.zero
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            // Infinite Canvas Background
            InfiniteCanvasView(
                offset: $offset,
                scale: $scale,
                lastScale: $lastScale
            )

            // Floating Top Bar
            VStack {
                TopBarView(isCheckVisible: $isTopBarCheckVisible)
                    .padding(.top, 50)
                    .padding(.horizontal)
                Spacer()
            }

            // Floating Bottom Bar
            VStack {
                Spacer()
                BottomBarView(isCheckVisible: $isTopBarCheckVisible)
                    .padding(.bottom, 30)
                    .padding(.horizontal)
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    CanvasView()
}
