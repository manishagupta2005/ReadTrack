//
//  BubbleFilter.swift
//  DevDen
//
//  Created by GU on 18/03/26.
//

import SwiftUI

struct BubbleFilter: View {
        let filters = ["All", "Unread", "Channels", "DMs","Mentions"]
        @State private var selected = "All"

        var body: some View {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(filters, id: \.self) { filter in
                        FilterChip(title: filter, isSelected: selected == filter, action: {
                            selected = filter
                        })
                    }
                }
                .padding(.horizontal)
            }
        }
}

#Preview {
    BubbleFilter()
}
