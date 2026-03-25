//
//  AvatarView.swift
//  DevDen
//
//  Created by devansh pratap singh on 24/03/26.
//

import SwiftUI

struct AvatarView: View {
    let urlString: String?
    
    var body: some View {
        if let urlString, let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
                    .frame(width: 45, height: 45)
                    .clipShape(Circle())
            } placeholder: {
                ProgressView()
                    .frame(width: 45, height: 45)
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
    AvatarView(urlString: "https://api.dicebear.com/7.x/avataaars/png?seed=kartik")
}
