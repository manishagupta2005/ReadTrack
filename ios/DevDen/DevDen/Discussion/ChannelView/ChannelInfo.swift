//
//  ChannelInfo.swift
//  DevDen
//
//  Created by devansh pratap singh on 24/03/26.
//

import SwiftUI
import Foundation


struct ChannelInfo: View {
    @Environment(DataStore.self) private var dataStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectionOption = 0
    let channel: Channel
    @State private var selectedMember: ChannelMember? = nil
    
    var onChatSelected: ((Conversation) -> Void)? = nil
    
    var body: some View {
        // 1. Wrap the entire sheet in a NavigationStack
        NavigationStack {
            VStack(spacing: 0) {
                
                // MARK: - Banner Header
                // (Custom ZStack close button is completely removed from here)
                ZStack(alignment: .bottomLeading) {
                    ChannelBannerView(urlString: channel.avatar)
                    
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.98)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    
                    VStack(alignment: .leading) {
                        Text(channel.name)
                            .font(.title)
                            .bold()
                            .foregroundStyle(.white)
                        
                        HStack {
                            Text("\(channel.members.count) members")
                                .foregroundStyle(.gray)
                            Text("\(dataStore.activeMembersMap[channel.id] ?? 0) online")
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding()
                }
                .frame(maxHeight: 220, alignment: .leading)
                
                // MARK: - Segmented Control
                Picker("Select", selection: $selectionOption) {
                    Text("Groups").tag(0)
                    Text("Members").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 20)
                
                // MARK: - Content Sections
                // MARK: - Content Sections
                // MARK: - Content Sections
                                if selectionOption == 1 {
                                    // --- MEMBERS SECTION ---
                                    let channelMembers = dataStore.members(of: channel.id)
                                    
                                    ScrollView {
                                        VStack(alignment: .leading) {
                                            ForEach(channelMembers) { member in
                                                if member.id != channelMembers.first?.id { Divider() }
                                                
                                                // Wrap the row directly in a Menu!
                                                Menu {
                                                    // Safely get the user's name for the actions
                                                    let user = dataStore.user(for: member.userId)
                                                    
                                                    Button {
                                                        print("Visit profile for \(user?.name ?? "User")")
                                                    } label: {
                                                        Label("Visit Profile", systemImage: "person.circle")
                                                    }
                                                    
                                                    Button {
                                                        print("Message \(user?.name ?? "User")")
                                                    } label: {
                                                        Label("Message", systemImage: "message")
                                                    }
                                                    
                                                    Button {
                                                        print("Add \(user?.name ?? "User") as Friend")
                                                    } label: {
                                                        Label("Add Friend", systemImage: "person.badge.plus")
                                                    }
                                                    
                                                    Button {
                                                        print("Share profile")
                                                    } label: {
                                                        Label("Share Profile", systemImage: "square.and.arrow.up")
                                                    }
                                                    
                                                } label: {
                                                    // The visual content the user actually taps
                                                    MemberRow(member: member, dataStore: dataStore)
                                                        .contentShape(Rectangle())
                                                }
                                                .buttonStyle(.plain) // Prevents the text from turning blue
                                            }
                                        }
                                        .padding()
                                        .background(.background.secondary)
                                        .clipShape(RoundedRectangle(cornerRadius: 34))
                                        .padding(.horizontal, 10)
                                    }
                                    // Notice how the big .confirmationDialog modifier is completely gone!
                                    
                                } else {                    // --- GROUPS SECTION ---
                    let allChannelGroups = dataStore.conversationsByChannel[channel.id] ?? []
                    let myJoinedConvoIDs = Set(
                        dataStore.conversationParticipants
                            .filter { $0.userId == dataStore.currentUser.id }
                            .map { $0.conversationId }
                    )
                    
                    let joinedGroups = allChannelGroups.filter { myJoinedConvoIDs.contains($0.id) }
                    let otherGroups = allChannelGroups.filter { !myJoinedConvoIDs.contains($0.id) }
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            
                            if !joinedGroups.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Joined Groups")
                                        .font(.headline)
                                        .foregroundStyle(.gray)
                                        .padding(.horizontal, 10)
                                    
                                    VStack(alignment: .leading, spacing: 0) {
                                        ForEach(joinedGroups) { convo in
                                            if convo.id != joinedGroups.first?.id { Divider() }
                                            
                                            Button {
                                                dismiss()
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                    onChatSelected?(convo)
                                                }
                                            } label: {
                                                ChannelConversationRow(convo: convo)
                                                    .padding()
                                                    .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .background(.background.secondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 24))
                                }
                            }
                            
                            if !otherGroups.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Other Groups")
                                        .font(.headline)
                                        .foregroundStyle(.gray)
                                        .padding(.horizontal, 10)
                                    
                                    VStack(alignment: .leading, spacing: 0) {
                                        ForEach(otherGroups) { convo in
                                            if convo.id != otherGroups.first?.id { Divider() }
                                            
                                            Button {
                                                dismiss()
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                    onChatSelected?(convo)
                                                }
                                            } label: {
                                                ChannelConversationRow(convo: convo)
                                                    .padding()
                                                    .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .background(.background.secondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 24))
                                }
                            }
                            
                            if joinedGroups.isEmpty && otherGroups.isEmpty {
                                Text("No groups available in this channel yet.")
                                    .font(.subheadline)
                                    .foregroundStyle(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.top, 40)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.bottom, 20)
                    }
                }
            }
            .ignoresSafeArea(edges: .top) // Forces the banner to the very top edge
            
            // 2. Add the native Toolbar
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        // Using the standard iOS blur-backed close button look
                        Image(systemName: "xmark")
                            .font(.title2)
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.gray, .thickMaterial)
                    }
                }
            }
            // 3. Make the navigation bar completely transparent so it doesn't block the image
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    let now = Date()

    let userKartik = User(
        id: UUID(),
        name: "Kartik",
        username: "kartik",
        email: "kartik@example.com",
        passwordHash: "hashed_password",
        avatarURL: "https://example.com/kartik.png",
        bio: nil,
        status: true,
        createdAt: now,
        updatedAt: now
    )
    let userPriyanshu = User(
        id: UUID(),
        name: "Priyanshu",
        username: "priyanshu",
        email: "priyanshu@example.com",
        passwordHash: "hashed_password",
        avatarURL: "https://example.com/priyanshu.png",
        bio: nil,
        status: true,
        createdAt: now,
        updatedAt: now
    )
    let userManisha = User(
        id: UUID(),
        name: "Manisha",
        username: "manisha",
        email: "manisha@example.com",
        passwordHash: "hashed_password",
        avatarURL: "https://example.com/manisha.png",
        bio: nil,
        status: true,
        createdAt: now,
        updatedAt: now
    )
    let userDevansh = User(
        id: UUID(),
        name: "Devansh",
        username: "devansh",
        email: "devansh@example.com",
        passwordHash: "hashed_password",
        avatarURL: "https://example.com/devansh.png",
        bio: nil,
        status: true,
        createdAt: now,
        updatedAt: now
    )
    let userAisha = User(
        id: UUID(),
        name: "Aisha",
        username: "aisha",
        email: "aisha@example.com",
        passwordHash: "hashed_password",
        avatarURL: "https://example.com/aisha.png",
        bio: nil,
        status: true,
        createdAt: now,
        updatedAt: now
    )

    let channel = Channel(
        id: UUID(),
        avatar: Optional("https://example.com/swiftui.png"),
        name: "SwiftUI Devs",
        description: nil,
        ownerId: userKartik.id,
        createdBy: userKartik.id,
        createdAt: now,
        members: [userKartik.id, userPriyanshu.id, userManisha.id, userDevansh.id, userAisha.id]
    )

    // 1. Just declare and assign directly. No 'do {}' block needed!
    let previewDataStore = DataStore()
    
    previewDataStore.users = [userKartik, userPriyanshu, userManisha, userDevansh, userAisha]
    
    previewDataStore.channelMembers = [
        ChannelMember(id: UUID(), channelId: channel.id, userId: userKartik.id, role: .admin, joinedAt: now),
        ChannelMember(id: UUID(), channelId: channel.id, userId: userPriyanshu.id, role: .member, joinedAt: now),
        ChannelMember(id: UUID(), channelId: channel.id, userId: userManisha.id, role: .member, joinedAt: now),
        ChannelMember(id: UUID(), channelId: channel.id, userId: userDevansh.id, role: .member, joinedAt: now),
        ChannelMember(id: UUID(), channelId: channel.id, userId: userAisha.id, role: .member, joinedAt: now)
    ]
    
    // 2. You MUST use 'return' here because of all the variable declarations above
    return ChannelInfo(channel: channel)
        .environment(previewDataStore)
}
