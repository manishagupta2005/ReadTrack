//
//  ChannelBannerView.swift
//  DevDen
//
//  Created by GU on 24/03/26.
//

import SwiftUI

struct ChannelBannerView: View {
    let urlString: String?
    
    var body: some View {
        if let urlString, let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
                    .frame(height: 220 )
                    .clipShape(RoundedRectangle(cornerRadius: 34))
            } placeholder: {
                ProgressView()
                    .frame(height: 220)
                    .clipShape(Circle())
            }
        } else {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 45, height: 45)
                .clipShape(Circle())
        }
    }
}

#Preview {
    ChannelBannerView(urlString: "https://tinyurl.com/54eraw6e")
}
