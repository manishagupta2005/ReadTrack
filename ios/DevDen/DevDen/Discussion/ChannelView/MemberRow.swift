//
//  MemberRow.swift
//  DevDen
//
//  Created by devansh pratap singh on 29/03/26.
//

import SwiftUI

struct MemberRow: View {
    
    let member: ChannelMember
    let dataStore: DataStore // Pass in the dataStore so we can search it
    
    var body: some View {
        // Now we can safely look up the user!
        if let user = dataStore.user(for: member.userId) {
 
                HStack {
                    AvatarView(urlString: user.avatarURL)
                    
                    VStack(alignment: .leading) {
                        Text(user.name)
                            .font(.headline)
                        Text("@\(user.username)")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    }
                }.frame(maxWidth: .infinity , alignment: .leading)
        } else {
            // Fallback just in case the user was deleted but the member record stayed
            HStack {
                Circle().fill(.gray).frame(width: 40, height: 40) // Dummy avatar
                Text("Unknown User ID: \(member.userId)")
            }
        }
    }
}

#Preview {
    let store = DataStore()
    let member = store.channelMembers.first!
    MemberRow(member: member, dataStore: store)
}
