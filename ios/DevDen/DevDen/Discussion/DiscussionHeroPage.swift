//
//  DiscussionHeroPage.swift
//  DevDen
//
//  Created by devansh pratap singh on 13/03/26.
//

import SwiftUI

struct DiscussionHeroPage: View {
    
    @Environment(DataStore.self) private var dataStore
    @State private var expandedChannelIDs: Set<UUID> = []
    @State private var searchText: String = ""
    
    // MARK: - Feed item

    /// A unified list item that is either a direct conversation or a channel group.
    enum FeedItem: Identifiable {
        case direct(Conversation)
        case channel(Channel)

        var id: UUID {
            switch self {
            case .direct(let c): return c.id
            case .channel(let ch): return ch.id
            }
        }

        
        func latestDate(convoMap: [UUID: [Conversation]]) -> Date {
            switch self {
            case .direct(let c):
                return c.lastMessageAt ?? .distantPast
            case .channel(let ch):
                return (convoMap[ch.id] ?? [])
                    .compactMap { $0.lastMessageAt }
                    .max() ?? .distantPast
            }
        }
    }

    // MARK: - Sorted feed

    private var sortedFeed: [FeedItem] {
        let convoMap = dataStore.conversationsByChannel
        let directs = dataStore.conversations
            .filter { $0.type == ConversationType.direct }
            .map { FeedItem.direct($0) }
        let channels = dataStore.channels.map { FeedItem.channel($0) }
        return (directs + channels)
            .sorted { $0.latestDate(convoMap: convoMap) > $1.latestDate(convoMap: convoMap) }
    }

    // MARK: - Body

    var body: some View {
        let activeMap = dataStore.activeMembersMap
        let convoMap = dataStore.conversationsByChannel

        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {

//                    self.header

                    GlassSearchBar(text: $searchText)

                    BubbleFilter()

                    self.unifiedFeed(activeMap: activeMap, convoMap: convoMap)
                }
                .padding()
            }
            .navigationTitle("Discussion")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {} label: {
                        Image(systemName: "plus")
                           
                    }
                }
            }
            .navigationDestination(for: Conversation.self) { convo in
                ChatDetailView(conversation: convo)
                    .environment(dataStore)
            }
        }
    }

//    private var header: some View {
//        HStack {
//            Text("Discussion")
//                .font(.largeTitle.bold())
//
//            Spacer()
//
//            Button {} label: {
//                Image(systemName: "plus")
//                    .font(.title)
//            }
//        }
//    }

    // MARK: - Unified feed

    @ViewBuilder
    private func unifiedFeed(
        activeMap: [UUID: Int],
        convoMap: [UUID: [Conversation]]
    ) -> some View {
        ForEach(sortedFeed) { item in
            switch item {
            case .direct(let convo):
                NavigationLink(value: convo) {
                    ConversationRow(convo: convo)
                }
                .buttonStyle(.plain)

            case .channel(let channel):
                channelCard(channel: channel, activeMap: activeMap, convoMap: convoMap)
            }
        }
    }

    // MARK: - Channel card

    private func channelCard(
        channel: Channel,
        activeMap: [UUID: Int],
        convoMap: [UUID: [Conversation]]
    ) -> some View {
        let isExpanded = expandedChannelIDs.contains(channel.id)

        return VStack(alignment: .leading, spacing: 10) {
            // Tappable header
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    if isExpanded {
                        expandedChannelIDs.remove(channel.id)
                    } else {
                        expandedChannelIDs.insert(channel.id)
                    }
                }
            } label: {
                HStack {
                    ChannelHeader(
                        channel: channel,
                        activeCount: activeMap[channel.id] ?? 0
                    )
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.gray)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
            }
            .buttonStyle(.plain)

            // Expandable conversations — sorted by recency
            if isExpanded {
                let sortedConvos = (convoMap[channel.id] ?? [])
                    .sorted { ($0.lastMessageAt ?? .distantPast) > ($1.lastMessageAt ?? .distantPast) }

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(sortedConvos) { convo in
                        Divider()

                        NavigationLink(value: convo) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("#").foregroundStyle(.accent)
                                    Text(convo.title ?? "User").bold()
                                    Spacer()
                                    if let time = convo.lastMessageAt {
                                        Text(time, style: .time).font(.caption)
                                    }
                                }
                                HStack {
                                    if let preview = convo.lastMessagePreview {
                                        Text("#").opacity(0)
                                        Text(preview)
                                            .font(.caption)
                                            .foregroundStyle(.gray)
                                            .lineLimit(1)
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding()
        .background(.background.secondary.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    struct ConversationRow: View {
        let convo: Conversation
        
        var body: some View {
            HStack(spacing: 12) {
                
                AvatarView(urlString: convo.avatar)
                
                VStack(alignment: .leading, spacing: 4) {
                    
                    HStack {
                        Text(convo.title ?? "User")
                            .bold()
                        
                        
                        Spacer()
                        
                        if let time = convo.lastMessageAt {
                            Text(time, style: .time)
                                .font(.caption)
                                .foregroundStyle(.accent)
                        }
                    }
                    
                    if let preview = convo.lastMessagePreview {
                        Text(preview)
                            .font(.caption)
                            .foregroundStyle(.gray)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                
            }
            .padding()
            .background(.background.secondary.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
    
    struct ChannelHeader: View {
        let channel: Channel
        let activeCount: Int
        
        var body: some View {
            HStack {
                AvatarView(urlString: channel.avatar)
                
                VStack(alignment: .leading) {
                    Text(channel.name)
                        .font(.headline)
                    Spacer()
                    
                    Text("\(activeCount) active")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }
        }
    }
    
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
}

#Preview {
    DiscussionHeroPage()
        .environment(DataStore())
}
