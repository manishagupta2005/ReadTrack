//
//  ChannelInfo.swift
//  DevDen
//
//  Created by devansh pratap singh on 24/03/26.
//

import SwiftUI

struct ChannelInfo: View {
    @Environment(DataStore.self) private var dataStore
    var body: some View {
        VStack{
            ZStack(alignment:.bottomLeading){
                ChannelBannerView(urlString: "https://tinyurl.com/54eraw6e")
                LinearGradient(
                       colors: [.clear, .black.opacity(0.9)],
                       startPoint: .center,
                       endPoint: .bottom
                   )
                VStack(alignment: .leading) {
                    Text("Placements")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    HStack{
                        
                    }
                    
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            
        }
    }
}

#Preview {
    ChannelInfo()
        .environment(DataStore())
}
