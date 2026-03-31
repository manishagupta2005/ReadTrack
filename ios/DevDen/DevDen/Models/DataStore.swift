//
//  DataStore.swift
//  DevDen
//
//  Created by Kartik Kaushik on 12/03/26.
//

import Foundation
import Observation

// MARK: - Mock DataStore

@Observable
class DataStore {
    
    // MARK: - Users
    
    var currentUser: User
    var users: [User]
    var currentUserId: UUID
    
    // MARK: - Channels (Communities)
    
    var channels: [Channel]
    var channelMembers: [ChannelMember]
    
    // MARK: - Conversations
    
    var conversations: [Conversation]
    var conversationParticipants: [ConversationParticipant]
    
    // MARK: - Messages
    
    var messages: [Message]
    var messageReactions: [MessageReaction]
    var messageReadReceipts: [MessageReadReceipt]
    
    // MARK: - Friends
    
    var friends: [Friend]
    var friendRequests: [FriendRequest]
    
    // MARK: - Posts
    
    var posts: [PostModel]
    var postMedia: [PostMedia]
    var postVotes: [PostVote]
    
    // MARK: - Communities
    
    var communities: [Community]
    
    // MARK: - Comments
        var comments: [Comment]
        var commentLikes: [CommentLike]
    
    // MARK: - Recommendations
    
    var recommendations: [RecommendationModel]
    
    // MARK: - Resources
     
     var resources: [Resource]
    
    // MARK: - Init
    
    init() {
        // ──────────────────────────────────
        // MARK: Mock Users
        // ──────────────────────────────────
        
        let now = Date()
        let calendar = Calendar.current
        
        let userKartik = User(
            id: UUID(),
            name: "Kartik Kaushik",
            username: "kartik_k",
            email: "kartik@devden.app",
            passwordHash: "hashed_pw_1",
            avatarURL: "https://api.dicebear.com/7.x/avataaars/png?seed=kartik",
            bio: "iOS dev • SwiftUI enthusiast • Building DevDen 🛠️",
            status: true,
            createdAt: calendar.date(byAdding: .month, value: -6, to: now)!,
            updatedAt: now
        )
        
        let userPriyanshu = User(
            id: UUID(),
            name: "Priyanshu Rathore",
            username: "priyanshu_dev",
            email: "priyanshu@devden.app",
            passwordHash: "hashed_pw_2",
            avatarURL: "https://api.dicebear.com/7.x/avataaars/png?seed=priyanshu",
            bio: "Full-stack developer | Open-source contributor",
            status: true,
            createdAt: calendar.date(byAdding: .month, value: -5, to: now)!,
            updatedAt: now
        )
        
        let userManisha = User(
            id: UUID(),
            name: "Manisha",
            username: "manisha_codes",
            email: "manisha@devden.app",
            passwordHash: "hashed_pw_3",
            avatarURL: "https://api.dicebear.com/7.x/avataaars/png?seed=manisha",
            bio: "UI/UX + SwiftUI • DSA nerd 📚",
            status: true,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!,
            updatedAt: now
        )
        
        let userDevansh = User(
            id: UUID(),
            name: "Devansh Pratap Singh",
            username: "devansh_ps",
            email: "devansh@devden.app",
            passwordHash: "hashed_pw_4",
            avatarURL: "https://api.dicebear.com/7.x/avataaars/png?seed=devansh",
            bio: "Backend & systems • Data modeling guru",
            status: true,
            createdAt: calendar.date(byAdding: .month, value: -3, to: now)!,
            updatedAt: now
        )
        
        let userAisha = User(
            id: UUID(),
            name : "Aisha Khnna",
            username: "aisha_r",
            email: "aisha@devden.app",
            passwordHash: "hashed_pw_5",
            avatarURL: "https://api.dicebear.com/7.x/avataaars/png?seed=aisha",
            bio: "ML engineer • Competitive programmer 🏆",
            status: true,
            createdAt: calendar.date(byAdding: .month, value: -2, to: now)!,
            updatedAt: now
        )
        
        self.currentUser = userKartik
        self.users = [userKartik, userPriyanshu, userManisha, userDevansh, userAisha]
        self.currentUserId = userKartik.id
        
        // ──────────────────────────────────
        // MARK: Mock Channels
        // ──────────────────────────────────
        
        let channelGeneral = Channel(
            id: UUID(),
            avatar: "https://tinyurl.com/54eraw6e",
            name: "Placements",
            description: "General discussion about anything and everything",
            ownerId: userKartik.id,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -6, to: now)!,
            members: [userKartik.id, userPriyanshu.id, userManisha.id, userDevansh.id, userAisha.id]
        )
        
        let channelSwiftUI = Channel(
            id: UUID(),
            avatar: "https://shorturl.at/EcQ3y",
            name: "swiftui-help",
            description: "Get help with SwiftUI questions and share tips",
            ownerId: userKartik.id,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -5, to: now)!,
            members: [userKartik.id, userManisha.id, userAisha.id]
        )
        
        let channelDSA = Channel(
            id: UUID(),
            avatar: "https://api.dicebear.com/9.x/bottts-neutral/png",
            name: "dsa-grind",
            description: "Daily DSA problems, solutions & discussions",
            ownerId: userManisha.id,
            createdBy: userManisha.id,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!,
            members: [userManisha.id, userAisha.id, userDevansh.id]
        )
        
        let channelProjects = Channel(
            id: UUID(),
            avatar: "https://api.dicebear.com/9.x/bottts-neutral/png?eyes=bulging,dizzy,eva",
            name: "project-showcase",
            description: "Show off your projects and get feedback",
            ownerId: userPriyanshu.id,
            createdBy: userPriyanshu.id,
            createdAt: calendar.date(byAdding: .month, value: -3, to: now)!,
            members: [userPriyanshu.id, userKartik.id, userDevansh.id]
        )
        
        self.channels = [channelGeneral, channelSwiftUI, channelDSA, channelProjects]
        
        // ──────────────────────────────────
        // MARK: Mock Channel Members
        // ──────────────────────────────────
        
        self.channelMembers = [
            // Everyone in general
            ChannelMember(id: UUID(), channelId: channelGeneral.id, userId: userKartik.id, role: .owner, joinedAt: channelGeneral.createdAt),
            ChannelMember(id: UUID(), channelId: channelGeneral.id, userId: userPriyanshu.id, role: .admin, joinedAt: calendar.date(byAdding: .day, value: 1, to: channelGeneral.createdAt)!),
            ChannelMember(id: UUID(), channelId: channelGeneral.id, userId: userManisha.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 2, to: channelGeneral.createdAt)!),
            ChannelMember(id: UUID(), channelId: channelGeneral.id, userId: userDevansh.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 3, to: channelGeneral.createdAt)!),
            ChannelMember(id: UUID(), channelId: channelGeneral.id, userId: userAisha.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 5, to: channelGeneral.createdAt)!),
            
            // SwiftUI channel
            ChannelMember(id: UUID(), channelId: channelSwiftUI.id, userId: userKartik.id, role: .owner, joinedAt: channelSwiftUI.createdAt),
            ChannelMember(id: UUID(), channelId: channelSwiftUI.id, userId: userManisha.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 2, to: channelSwiftUI.createdAt)!),
            ChannelMember(id: UUID(), channelId: channelSwiftUI.id, userId: userAisha.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 4, to: channelSwiftUI.createdAt)!),
            
            // DSA channel
            ChannelMember(id: UUID(), channelId: channelDSA.id, userId: userManisha.id, role: .owner, joinedAt: channelDSA.createdAt),
            ChannelMember(id: UUID(), channelId: channelDSA.id, userId: userAisha.id, role: .admin, joinedAt: calendar.date(byAdding: .day, value: 1, to: channelDSA.createdAt)!),
            ChannelMember(id: UUID(), channelId: channelDSA.id, userId: userDevansh.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 3, to: channelDSA.createdAt)!),
            
            // Projects channel
            ChannelMember(id: UUID(), channelId: channelProjects.id, userId: userPriyanshu.id, role: .owner, joinedAt: channelProjects.createdAt),
            ChannelMember(id: UUID(), channelId: channelProjects.id, userId: userKartik.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 1, to: channelProjects.createdAt)!),
            ChannelMember(id: UUID(), channelId: channelProjects.id, userId: userDevansh.id, role: .member, joinedAt: calendar.date(byAdding: .day, value: 2, to: channelProjects.createdAt)!),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Conversations
        // ──────────────────────────────────
        
        let convGeneral = Conversation(
            id: UUID(),
            type: .group,
            channelId: channelGeneral.id,
            title: "DSA Placements",
            createdBy: userKartik.id,
            createdAt: channelGeneral.createdAt,

            lastMessageAt: calendar.date(byAdding: .minute, value: -20, to: now),
            lastMessagePreview: "This is the last message",
            lastMessageSenderId: userAisha.id
            
        )
        let convPlacements = Conversation(
            id: UUID(),
            type: .group,
            channelId: channelGeneral.id,
            title: "Placements",
            createdBy: userKartik.id,
            createdAt: channelGeneral.createdAt,
            lastMessageAt: calendar.date(byAdding: .minute, value: -12, to: now),

            lastMessagePreview: "This is the last message",
            lastMessageSenderId: userAisha.id
            
        )
        
        let convSwiftUI = Conversation(
            id: UUID(),
            type: .group,
            channelId: channelSwiftUI.id,
            title: "swiftui-help",
            createdBy: userKartik.id,
            createdAt: channelSwiftUI.createdAt,
            lastMessageAt: calendar.date(byAdding: .hour, value: -1, to: now),
            lastMessageSenderId: userAisha.id

        )
        
        let convDSA = Conversation(
            id: UUID(),
            type: .group,
            channelId: channelDSA.id,
            title: "dsa-grind",
            createdBy: userManisha.id,
            createdAt: channelDSA.createdAt,
            lastMessageAt: calendar.date(byAdding: .hour, value: -3, to: now),
            lastMessageSenderId: userAisha.id

        )
        
        let convDMKartikPriyanshu = Conversation(
            id: UUID(),
            type: .direct,
            channelId: nil,
            title: userPriyanshu.username,
            avatar: userPriyanshu.avatarURL,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!,

            lastMessageAt: calendar.date(byAdding: .minute, value: -3, to: now),
            lastMessagePreview: "You know there’s a way we can use segment tree to solve LC01-2sum",
            lastMessageSenderId: userKartik.id
            


        )
        let convDMKartikManisha = Conversation(
            id: UUID(),
            type: .direct,
            channelId: nil,
            title: userManisha.username,
            avatar: userManisha.avatarURL,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!,
            lastMessageAt: calendar.date(byAdding: .minute, value: -20, to: now),
            lastMessagePreview: "You know there’s a way we can use segment tree to solve LC01-2sum",
            lastMessageSenderId: userKartik.id
            


        )
        let convDMKartikAisha = Conversation(
            id: UUID(),
            type: .direct,
            channelId: nil,
            title: userAisha.username,
            avatar: userAisha.avatarURL,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!,
            lastMessageAt: calendar.date(byAdding: .minute, value: -60, to: now),
            lastMessagePreview: "You know there’s a way we can use segment tree to solve LC01-2sum",
            lastMessageSenderId: userKartik.id
            


        )
        let convDMKartikDevansh = Conversation(
            id: UUID(),
            type: .direct,
            channelId: nil,
            title: userDevansh.username,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!,
            lastMessageAt: calendar.date(byAdding: .minute, value: -50, to: now),
            lastMessagePreview: "You know there’s a way we can use segment tree to solve LC01-2sum",
            lastMessageSenderId: userKartik.id
            


        )
        let convGroupProject = Conversation(
            id: UUID(),
            type: .channel,
            channelId: nil,
            title: "DevDen Core Team",
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -2, to: now)!,

            lastMessageAt: calendar.date(byAdding: .hour, value: -4, to: now),
            lastMessageSenderId: userAisha.id

        )
        
        self.conversations = [convGeneral, convSwiftUI, convDSA, convDMKartikPriyanshu, convGroupProject, convDMKartikManisha,convDMKartikAisha, convDMKartikDevansh, convPlacements]
        // ──────────────────────────────────
        // MARK: Mock Conversation Participants
        // ──────────────────────────────────
        
        self.conversationParticipants = [
            // DM: Kartik ↔ Priyanshu
            ConversationParticipant(id: UUID(), conversationId: convDMKartikPriyanshu.id, userId: userKartik.id, joinedAt: convDMKartikPriyanshu.createdAt),
            ConversationParticipant(id: UUID(), conversationId: convDMKartikPriyanshu.id, userId: userPriyanshu.id, joinedAt: convDMKartikPriyanshu.createdAt),
            
            // Group: Core Team
            ConversationParticipant(id: UUID(), conversationId: convGroupProject.id, userId: userKartik.id, joinedAt: convGroupProject.createdAt),
            ConversationParticipant(id: UUID(), conversationId: convGroupProject.id, userId: userPriyanshu.id, joinedAt: convGroupProject.createdAt),
            ConversationParticipant(id: UUID(), conversationId: convGroupProject.id, userId: userManisha.id, joinedAt: convGroupProject.createdAt),
            ConversationParticipant(id: UUID(), conversationId: convGroupProject.id, userId: userDevansh.id, joinedAt: convGroupProject.createdAt),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Messages
        // ──────────────────────────────────
        
        let msg1 = Message(
            id: UUID(),
            conversationId: convGeneral.id,
            senderId: userKartik.id,
            content: "Hey everyone! Welcome to DevDen 🎉",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -5, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg2 = Message(
            id: UUID(),
            conversationId: convGeneral.id,
            senderId: userPriyanshu.id,
            content: "Thanks for setting this up! Looks great so far.",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -4, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg3 = Message(
            id: UUID(),
            conversationId: convGeneral.id,
            senderId: userManisha.id,
            content: "Love the UI! The glass effect cards are 🔥",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -3, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg4 = Message(
            id: UUID(),
            conversationId: convGeneral.id,
            senderId: userDevansh.id,
            content: "Data models are all set. Let me know if you need any changes to the schema.",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -10, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg5 = Message(
            id: UUID(),
            conversationId: convGeneral.id,
            senderId: userAisha.id,
            content: "Just joined! Excited to contribute 💪",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .minute, value: -15, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg6 = Message(
            id: UUID(),
            conversationId: convSwiftUI.id,
            senderId: userManisha.id,
            content: "Anyone know how to get `@Observable` working with environment? I keep getting type errors.",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -2, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg7 = Message(
            id: UUID(),
            conversationId: convSwiftUI.id,
            senderId: userKartik.id,
            content: "Use `@Environment(DataStore.self) var store` — no key path needed with Observation!",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -1, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg8 = Message(
            id: UUID(),
            conversationId: convDMKartikPriyanshu.id,
            senderId: userPriyanshu.id,
            content: "Hey, can you review my PR for the post feed? 🙏",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -1, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg9 = Message(
            id: UUID(),
            conversationId: convDMKartikPriyanshu.id,
            senderId: userKartik.id,
            content: "Sure, on it now! Looks clean btw ✅",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .minute, value: -30, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        let msg10 = Message(
            id: UUID(),
            conversationId: convGroupProject.id,
            senderId: userKartik.id,
            content: "Team sync at 4pm today — we need to finalize the mock data layer before the demo.",
            mediaURL: nil,
            createdAt: calendar.date(byAdding: .hour, value: -2, to: now)!,
            editedAt: nil,
            isDeleted: false
        )
        
        self.messages = [msg1, msg2, msg3, msg4, msg5, msg6, msg7, msg8, msg9, msg10]
        
        // ──────────────────────────────────
        // MARK: Mock Message Reactions
        // ──────────────────────────────────
        
        self.messageReactions = [
            MessageReaction(id: UUID(), messageId: msg1.id, userId: userPriyanshu.id, emoji: "🎉", createdAt: calendar.date(byAdding: .hour, value: -4, to: now)!),
            MessageReaction(id: UUID(), messageId: msg1.id, userId: userManisha.id, emoji: "🎉", createdAt: calendar.date(byAdding: .hour, value: -4, to: now)!),
            MessageReaction(id: UUID(), messageId: msg1.id, userId: userAisha.id, emoji: "👋", createdAt: calendar.date(byAdding: .minute, value: -14, to: now)!),
            MessageReaction(id: UUID(), messageId: msg3.id, userId: userKartik.id, emoji: "🔥", createdAt: calendar.date(byAdding: .hour, value: -2, to: now)!),
            MessageReaction(id: UUID(), messageId: msg5.id, userId: userKartik.id, emoji: "💪", createdAt: calendar.date(byAdding: .minute, value: -10, to: now)!),
            MessageReaction(id: UUID(), messageId: msg7.id, userId: userManisha.id, emoji: "🙌", createdAt: calendar.date(byAdding: .minute, value: -50, to: now)!),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Read Receipts
        // ──────────────────────────────────
        
        self.messageReadReceipts = [
            MessageReadReceipt(id: UUID(), messageId: msg1.id, userId: userPriyanshu.id, readAt: calendar.date(byAdding: .hour, value: -4, to: now)!),
            MessageReadReceipt(id: UUID(), messageId: msg1.id, userId: userManisha.id, readAt: calendar.date(byAdding: .hour, value: -3, to: now)!),
            MessageReadReceipt(id: UUID(), messageId: msg9.id, userId: userPriyanshu.id, readAt: calendar.date(byAdding: .minute, value: -25, to: now)!),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Friends & Requests
        // ──────────────────────────────────
        
        self.friends = [
            Friend(id: UUID(), userId: userKartik.id, friendId: userPriyanshu.id, createdAt: calendar.date(byAdding: .month, value: -5, to: now)!),
            Friend(id: UUID(), userId: userKartik.id, friendId: userManisha.id, createdAt: calendar.date(byAdding: .month, value: -4, to: now)!),
            Friend(id: UUID(), userId: userKartik.id, friendId: userDevansh.id, createdAt: calendar.date(byAdding: .month, value: -3, to: now)!),
            Friend(id: UUID(), userId: userPriyanshu.id, friendId: userManisha.id, createdAt: calendar.date(byAdding: .month, value: -3, to: now)!),
            Friend(id: UUID(), userId: userManisha.id, friendId: userAisha.id, createdAt: calendar.date(byAdding: .month, value: -1, to: now)!),
        ]
        
        self.friendRequests = [
            FriendRequest(id: UUID(), senderId: userAisha.id, receiverId: userKartik.id, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!),
            FriendRequest(id: UUID(), senderId: userDevansh.id, receiverId: userAisha.id, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Communities
        // ──────────────────────────────────
        
        let communityiOS = Community(
            id: UUID(),
            name: "iOS Developers",
            description: "A community for iOS developers to share knowledge, ask questions, and collaborate.",
            iconURL: "https://api.dicebear.com/7.x/identicon/png?seed=ios",
            memberCount: 1240,
            createdBy: userKartik.id,
            createdAt: calendar.date(byAdding: .month, value: -6, to: now)!
            
        )
        
        let communityCP = Community(
            id: UUID(),
            name: "Competitive Programming",
            description: "Daily problems, contest discussions, and editorial breakdowns.",
            iconURL: "https://api.dicebear.com/7.x/identicon/png?seed=cp",
            memberCount: 890,
            createdBy: userAisha.id,
            createdAt: calendar.date(byAdding: .month, value: -4, to: now)!
        )
        
        let communityMLAI = Community(
            id: UUID(),
            name: "ML & AI Hub",
            description: "Explore machine learning, deep learning, and AI research together.",
            iconURL: "https://api.dicebear.com/7.x/identicon/png?seed=mlai",
            memberCount: 675,
            createdBy: userAisha.id,
            createdAt: calendar.date(byAdding: .month, value: -2, to: now)!
        )
        
        self.communities = [communityiOS, communityCP, communityMLAI]
        
        // ──────────────────────────────────
        // MARK: Mock Posts
        // ──────────────────────────────────
        
        let post1 = PostModel(
            id: UUID(),
            authorId: userPriyanshu.id,
            communityId: communityiOS.id,
            title: "WWDC 2026 Predictions Thread ",
            description: "What are your predictions for WWDC this year? I'm betting on major SwiftUI improvements and possibly a new framework for spatial computing.",
//            mediaURL: nil,
            mediaURL: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQwnibB__pD_ZcOKwi4FIBKCvqvulFZGAhz1w&s",
            upvotes: 342,
            commentsCount: 89,
            shares: 56,
            isTrending: true,
            createdAt: calendar.date(byAdding: .hour, value: -8, to: now)!,
            updatedAt: nil,
            type: "discussion"
        )
        
        let post2 = PostModel(
            id: UUID(),
            authorId: userManisha.id,
            communityId: communityCP.id,
            title: "Solved 500 LeetCode Problems — Here's What I Learned",
            description: "After grinding for 6 months, here are the patterns that helped me the most. Thread ",
            mediaURL: "https://assets.leetcode.com/users/images/f9d85da8-764d-4cdc-a815-4644e049f5a9_1702026454.0211341.png",
            upvotes: 1250,
            commentsCount: 173,
            shares: 420,
            isTrending: true,
            createdAt: calendar.date(byAdding: .hour, value: -12, to: now)!,
            updatedAt: nil,
            type: "article"
        )
        
        let post3 = PostModel(
            id: UUID(),
            authorId: userKartik.id,
            communityId: communityiOS.id,
            title: "Redesigning the DevDen Profile Page 🎨",
            description: "Just wrapped up the new profile page using SwiftUI 6 and the new Observation framework. What do you guys think of the Apple Fitness-style performance cards?",
            mediaURL: "https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?q=80&w=1000&auto=format&fit=crop",
            upvotes: 567,
            commentsCount: 42,
            shares: 98,
            isTrending: true,
            createdAt: calendar.date(byAdding: .day, value: -1, to: now)!,
            updatedAt: nil,
            type: "showcase"
        )
        
        let post4 = PostModel(
            id: UUID(),
            authorId: userAisha.id,
            communityId: communityMLAI.id,
            title: "Transformer from Scratch in Swift?",
            description: "Has anyone tried implementing a basic transformer architecture using Accelerate or Metal? Looking for collaborators.",
            mediaURL: "https://images.unsplash.com/photo-1677442136019-21780ecad995?q=80&w=1000&auto=format&fit=crop",
            upvotes: 89,
            commentsCount: 31,
            shares: 12,
            isTrending: false,
            createdAt: calendar.date(byAdding: .day, value: -2, to: now)!,
            updatedAt: nil,
            type: "question"
        )
        
        let post5 = PostModel(
            id: UUID(),
            authorId: userDevansh.id,
            communityId: communityiOS.id,
            title: "Clean Architecture for SwiftUI Apps",
            description: "How I structure my SwiftUI projects with clear separation between data, domain, and presentation layers.",
            mediaURL: "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=1000&auto=format&fit=crop",
            upvotes: 234,
            commentsCount: 55,
            shares: 78,
            isTrending: false,
            createdAt: calendar.date(byAdding: .day, value: -3, to: now)!,
            updatedAt: nil,
            type: "article"
        )
        
        self.posts = [post1, post2, post3, post4, post5]
        
        // ──────────────────────────────────
        // MARK: Mock Post Media
        // ──────────────────────────────────
        
        self.postMedia = [
            PostMedia(id: UUID(), postId: post3.id, mediaURL: "https://example.com/canvas-screenshot-1.png", mediaType: .image),
            PostMedia(id: UUID(), postId: post3.id, mediaURL: "https://example.com/canvas-demo.mp4", mediaType: .video),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Post Votes
        // ──────────────────────────────────
        
        self.postVotes = [
            PostVote(id: UUID(), postId: post1.id, userId: userKartik.id, voteType: .upvote, createdAt: calendar.date(byAdding: .hour, value: -7, to: now)!),
            PostVote(id: UUID(), postId: post1.id, userId: userManisha.id, voteType: .upvote, createdAt: calendar.date(byAdding: .hour, value: -6, to: now)!),
            PostVote(id: UUID(), postId: post2.id, userId: userKartik.id, voteType: .upvote, createdAt: calendar.date(byAdding: .hour, value: -10, to: now)!),
            PostVote(id: UUID(), postId: post2.id, userId: userPriyanshu.id, voteType: .upvote, createdAt: calendar.date(byAdding: .hour, value: -9, to: now)!),
            PostVote(id: UUID(), postId: post3.id, userId: userPriyanshu.id, voteType: .upvote, createdAt: calendar.date(byAdding: .hour, value: -20, to: now)!),
            PostVote(id: UUID(), postId: post4.id, userId: userDevansh.id, voteType: .downvote, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!),
        ]
        
        
        // ──────────────────────────────────
        // MARK: Mock Comments
        // ──────────────────────────────────

        
        
        let resource1 = Resource(
            id: UUID(),
            createdBy: userManisha.id,
            title: "A2Z DSA Sheet",
            source: "TakeUForward",
            description: "Foundational Roadmap",
            imageName: "tuf",
            createdAt: now,
            type: .practice,
            upvotes: 2300,
            comments: 173,
            shares: 1100,
            level: "Beginner → Intermediate",
            topic: "Arrays, Patterns",
            format: "Practice-driven",
            overViewDescription: "A complete step-by-step roadmap covering all essential DSA topics...",
            
            link: "https://takeuforward.org/dsa/strivers-a2z-sheet-learn-dsa-a-to-z"   // ✅ ADD
        )

        let resource2 = Resource(
            id: UUID(),
            createdBy: userKartik.id,
            title: "Introduction to Algo",
            source: "CLRS",
            description: "Algorithmic Reference",
            imageName: "Image 2",
            createdAt: now,
            type: .theory,
            upvotes: 1200,
            comments: 95,
            shares: 400,
            level: "Intermediate → Advanced",
            topic: "Algorithms, Complexity",
            format: "Theory",
            overViewDescription: "A foundational book...",
            
            link: "https://mitpress.mit.edu/9780262046305/introduction-to-algorithms/"   // ✅ ADD
        )

        let resource3 = Resource(
            id: UUID(),
            createdBy: userPriyanshu.id,
            title: "SwiftUI Full Course",
            source: "Fundamentals of Swift",
            description: "Learn SwiftUI from scratch",
            imageName: "swift",
            createdAt: now,
            type: .video,
            upvotes: 1600,
            comments: 389,
            shares: 870,
            level: "Beginner",
            topic: "SwiftUI, iOS Development",
            format: "Video",
            overViewDescription: "A complete beginner-friendly course...",
            
            link: "https://www.youtube.com/watch?v=F2ojC6TNwws"   // ✅ ADD
        )

        let resource4 = Resource(
            id: UUID(),
            createdBy: userPriyanshu.id,
            title: "Arrays Reference",
            source: "GeeksforGeeks",
            description: "Fundamental DSA topic",
            imageName: "gfg",
            createdAt: now,
            type: .video,
            upvotes: 300,
            comments: 60,
            shares: 20,
            level: "Beginner",
            topic: "Arrays",
            format: "Article",
            overViewDescription: "Covers all important array concepts...",
            
            link: "https://www.geeksforgeeks.org/array-data-structure/"   // ✅ ADD
        )

        let resource5 = Resource(
            id: UUID(),
            createdBy: userManisha.id,
            title: "A2Z DSA Sheet",
            source: "TakeUForward",
            description: "Foundational Roadmap",
            imageName: "tuf",
            createdAt: now,
            type: .practice,
            upvotes: 2300,
            comments: 173,
            shares: 1100,
            level: "Beginner → Intermediate",
            topic: "DSA, Patterns",
            format: "Practice",
            overViewDescription: "Structured problem list designed...",
            
            link: "https://takeuforward.org/dsa/strivers-a2z-sheet-learn-dsa-a-to-z"   // ✅ ADD
        )

        self.resources = [resource1, resource2, resource3, resource4, resource5]

        // ──────────────────────────────────
        // MARK: Comments
        // ──────────────────────────────────

        // ---------- RESOURCE 1 ----------

        let c1 = Comment(id: UUID(), postId: resource1.id, authorId: userManisha.id, parentCommentId: nil, content: "Efforts finally paid off.", likes: 23, createdAt: now, updatedAt: nil)

        let c2 = Comment(id: UUID(), postId: resource1.id, authorId: userKartik.id, parentCommentId: c1.id, content: "Same here 🔥", likes: 40, createdAt: now, updatedAt: nil)

        let c3 = Comment(id: UUID(), postId: resource1.id, authorId: userDevansh.id, parentCommentId: c1.id, content: "Best sheet honestly", likes: 55, createdAt: now, updatedAt: nil)

        let c4 = Comment(id: UUID(), postId: resource1.id, authorId: userAisha.id, parentCommentId: nil, content: "Loved the structure", likes: 30, createdAt: now, updatedAt: nil)

        let c5 = Comment(id: UUID(), postId: resource1.id, authorId: userKartik.id, parentCommentId: c4.id, content: "Yes very organized", likes: 18, createdAt: now, updatedAt: nil)

        let c6 = Comment(id: UUID(), postId: resource1.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Helped in interviews", likes: 60, createdAt: now, updatedAt: nil)

        let c7 = Comment(id: UUID(), postId: resource1.id, authorId: userDevansh.id, parentCommentId: nil, content: "Must do for beginners", likes: 21, createdAt: now, updatedAt: nil)

        let c8 = Comment(id: UUID(), postId: resource1.id, authorId: userAisha.id, parentCommentId: nil, content: "Highly recommended", likes: 33, createdAt: now, updatedAt: nil)


        // ---------- RESOURCE 2 ----------

        let c9 = Comment(id: UUID(), postId: resource2.id, authorId: userKartik.id, parentCommentId: nil, content: "CLRS is tough but gold", likes: 90, createdAt: now, updatedAt: nil)

        let c10 = Comment(id: UUID(), postId: resource2.id, authorId: userDevansh.id, parentCommentId: c9.id, content: "Agree 💯", likes: 40, createdAt: now, updatedAt: nil)

        let c11 = Comment(id: UUID(), postId: resource2.id, authorId: userAisha.id, parentCommentId: nil, content: "Not beginner friendly", likes: 22, createdAt: now, updatedAt: nil)

        let c12 = Comment(id: UUID(), postId: resource2.id, authorId: userManisha.id, parentCommentId: nil, content: "Great for concepts", likes: 60, createdAt: now, updatedAt: nil)

        let c13 = Comment(id: UUID(), postId: resource2.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Loved greedy section", likes: 35, createdAt: now, updatedAt: nil)

        let c14 = Comment(id: UUID(), postId: resource2.id, authorId: userKartik.id, parentCommentId: nil, content: "Classic book", likes: 45, createdAt: now, updatedAt: nil)

        let c15 = Comment(id: UUID(), postId: resource2.id, authorId: userDevansh.id, parentCommentId: nil, content: "Heavy but worth it", likes: 27, createdAt: now, updatedAt: nil)

        let c16 = Comment(id: UUID(), postId: resource2.id, authorId: userAisha.id, parentCommentId: nil, content: "Helped in exams", likes: 19, createdAt: now, updatedAt: nil)


        // ---------- RESOURCE 3 ----------

        let c17 = Comment(id: UUID(), postId: resource3.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Best SwiftUI course", likes: 120, createdAt: now, updatedAt: nil)

        let c18 = Comment(id: UUID(), postId: resource3.id, authorId: userManisha.id, parentCommentId: c17.id, content: "Loved animations part", likes: 50, createdAt: now, updatedAt: nil)

        let c19 = Comment(id: UUID(), postId: resource3.id, authorId: userAisha.id, parentCommentId: nil, content: "Very beginner friendly", likes: 70, createdAt: now, updatedAt: nil)

        let c20 = Comment(id: UUID(), postId: resource3.id, authorId: userDevansh.id, parentCommentId: nil, content: "Clear explanation", likes: 60, createdAt: now, updatedAt: nil)

        let c21 = Comment(id: UUID(), postId: resource3.id, authorId: userKartik.id, parentCommentId: nil, content: "Helped me build app", likes: 80, createdAt: now, updatedAt: nil)

        let c22 = Comment(id: UUID(), postId: resource3.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Loved UI section", likes: 35, createdAt: now, updatedAt: nil)

        let c23 = Comment(id: UUID(), postId: resource3.id, authorId: userAisha.id, parentCommentId: nil, content: "Super helpful", likes: 44, createdAt: now, updatedAt: nil)

        let c24 = Comment(id: UUID(), postId: resource3.id, authorId: userDevansh.id, parentCommentId: nil, content: "Clean code teaching", likes: 29, createdAt: now, updatedAt: nil)


        // ---------- RESOURCE 4 ----------

        let c25 = Comment(id: UUID(), postId: resource4.id, authorId: userAisha.id, parentCommentId: nil, content: "Good reference", likes: 20, createdAt: now, updatedAt: nil)

        let c26 = Comment(id: UUID(), postId: resource4.id, authorId: userManisha.id, parentCommentId: nil, content: "Simple explanation", likes: 25, createdAt: now, updatedAt: nil)

        let c27 = Comment(id: UUID(), postId: resource4.id, authorId: userKartik.id, parentCommentId: nil, content: "Nice examples", likes: 18, createdAt: now, updatedAt: nil)

        let c28 = Comment(id: UUID(), postId: resource4.id, authorId: userDevansh.id, parentCommentId: nil, content: "Good for revision", likes: 21, createdAt: now, updatedAt: nil)

        let c29 = Comment(id: UUID(), postId: resource4.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Short and crisp", likes: 16, createdAt: now, updatedAt: nil)

        let c30 = Comment(id: UUID(), postId: resource4.id, authorId: userAisha.id, parentCommentId: nil, content: "Beginner friendly", likes: 30, createdAt: now, updatedAt: nil)

        let c31 = Comment(id: UUID(), postId: resource4.id, authorId: userManisha.id, parentCommentId: nil, content: "Helpful notes", likes: 22, createdAt: now, updatedAt: nil)

        let c32 = Comment(id: UUID(), postId: resource4.id, authorId: userKartik.id, parentCommentId: nil, content: "Good coverage", likes: 14, createdAt: now, updatedAt: nil)


        // ---------- RESOURCE 5 ----------

        let c33 = Comment(id: UUID(), postId: resource5.id, authorId: userManisha.id, parentCommentId: nil, content: "Best practice sheet", likes: 90, createdAt: now, updatedAt: nil)

        let c34 = Comment(id: UUID(), postId: resource5.id, authorId: userKartik.id, parentCommentId: nil, content: "Improved my logic", likes: 75, createdAt: now, updatedAt: nil)

        let c35 = Comment(id: UUID(), postId: resource5.id, authorId: userDevansh.id, parentCommentId: nil, content: "Good difficulty progression", likes: 60, createdAt: now, updatedAt: nil)

        let c36 = Comment(id: UUID(), postId: resource5.id, authorId: userAisha.id, parentCommentId: nil, content: "Loved patterns section", likes: 44, createdAt: now, updatedAt: nil)

        let c37 = Comment(id: UUID(), postId: resource5.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Great practice", likes: 39, createdAt: now, updatedAt: nil)

        let c38 = Comment(id: UUID(), postId: resource5.id, authorId: userManisha.id, parentCommentId: nil, content: "Highly recommended", likes: 52, createdAt: now, updatedAt: nil)

        let c39 = Comment(id: UUID(), postId: resource5.id, authorId: userKartik.id, parentCommentId: nil, content: "Must try", likes: 33, createdAt: now, updatedAt: nil)

        let c40 = Comment(id: UUID(), postId: resource5.id, authorId: userDevansh.id, parentCommentId: nil, content: "Solid roadmap", likes: 27, createdAt: now, updatedAt: nil)

        // ──────────────────────────────────
        // MARK: Mock Post Comments
        // ──────────────────────────────────

        // ---------- POST 1: WWDC 2026 Predictions ----------

        let pc1 = Comment(id: UUID(), postId: post1.id, authorId: userKartik.id, parentCommentId: nil, content: "Spatial computing framework is almost guaranteed at this point. Vision Pro needs more dev tools.", likes: 67, createdAt: calendar.date(byAdding: .hour, value: -7, to: now)!, updatedAt: nil)

        let pc2 = Comment(id: UUID(), postId: post1.id, authorId: userAisha.id, parentCommentId: pc1.id, content: "Agreed. RealityKit 3 or something built on top of SwiftUI would make sense.", likes: 34, createdAt: calendar.date(byAdding: .hour, value: -6, to: now)!, updatedAt: nil)

        let pc3 = Comment(id: UUID(), postId: post1.id, authorId: userDevansh.id, parentCommentId: nil, content: "I'm predicting a complete SwiftData overhaul. The current API has too many rough edges.", likes: 52, createdAt: calendar.date(byAdding: .hour, value: -6, to: now)!, updatedAt: nil)

        let pc4 = Comment(id: UUID(), postId: post1.id, authorId: userPriyanshu.id, parentCommentId: pc3.id, content: "100%. SwiftData migrations are painful right now.", likes: 29, createdAt: calendar.date(byAdding: .hour, value: -5, to: now)!, updatedAt: nil)

        let pc5 = Comment(id: UUID(), postId: post1.id, authorId: userManisha.id, parentCommentId: nil, content: "Hoping for better multiplatform support. Mac Catalyst still feels like an afterthought.", likes: 41, createdAt: calendar.date(byAdding: .hour, value: -5, to: now)!, updatedAt: nil)

        let pc6 = Comment(id: UUID(), postId: post1.id, authorId: userKartik.id, parentCommentId: pc5.id, content: "SwiftUI on Mac has come a long way but yeah still not there yet.", likes: 18, createdAt: calendar.date(byAdding: .hour, value: -4, to: now)!, updatedAt: nil)

        let pc7 = Comment(id: UUID(), postId: post1.id, authorId: userAisha.id, parentCommentId: nil, content: "My hot take — on-device AI APIs built into the OS. Apple Intelligence 2.0.", likes: 88, createdAt: calendar.date(byAdding: .hour, value: -3, to: now)!, updatedAt: nil)

        let pc8 = Comment(id: UUID(), postId: post1.id, authorId: userDevansh.id, parentCommentId: pc7.id, content: "That would be huge for privacy-focused ML apps.", likes: 45, createdAt: calendar.date(byAdding: .hour, value: -2, to: now)!, updatedAt: nil)


        // ---------- POST 2: 500 LeetCode Problems ----------

        let pc9 = Comment(id: UUID(), postId: post2.id, authorId: userKartik.id, parentCommentId: nil, content: "The sliding window pattern alone unlocked like 40 problems for me. Game changer.", likes: 120, createdAt: calendar.date(byAdding: .hour, value: -11, to: now)!, updatedAt: nil)

        let pc10 = Comment(id: UUID(), postId: post2.id, authorId: userAisha.id, parentCommentId: pc9.id, content: "Same. Once you see it you can't unsee it in every array problem.", likes: 74, createdAt: calendar.date(byAdding: .hour, value: -10, to: now)!, updatedAt: nil)

        let pc11 = Comment(id: UUID(), postId: post2.id, authorId: userDevansh.id, parentCommentId: nil, content: "Did you track your solve rate over time? Curious how the first 100 compare to the last 100.", likes: 55, createdAt: calendar.date(byAdding: .hour, value: -10, to: now)!, updatedAt: nil)

        let pc12 = Comment(id: UUID(), postId: post2.id, authorId: userManisha.id, parentCommentId: pc11.id, content: "First 100 took me 3 months. Last 100 took 3 weeks. Pattern recognition really does compound.", likes: 98, createdAt: calendar.date(byAdding: .hour, value: -9, to: now)!, updatedAt: nil)

        let pc13 = Comment(id: UUID(), postId: post2.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Which topics gave you the most trouble? Trees and graphs wrecked me for a while.", likes: 63, createdAt: calendar.date(byAdding: .hour, value: -8, to: now)!, updatedAt: nil)

        let pc14 = Comment(id: UUID(), postId: post2.id, authorId: userManisha.id, parentCommentId: pc13.id, content: "DP honestly. Trees clicked after a week but DP still surprises me sometimes.", likes: 47, createdAt: calendar.date(byAdding: .hour, value: -7, to: now)!, updatedAt: nil)

        let pc15 = Comment(id: UUID(), postId: post2.id, authorId: userKartik.id, parentCommentId: nil, content: "This is exactly the motivation I needed today. Just hit 200 and was feeling stuck.", likes: 82, createdAt: calendar.date(byAdding: .hour, value: -6, to: now)!, updatedAt: nil)


        // ---------- POST 3: Canvas Editor in SwiftUI ----------

        let pc16 = Comment(id: UUID(), postId: post3.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "The syntax highlighting looks incredible. Are you parsing the tokens manually or using a library?", likes: 71, createdAt: calendar.date(byAdding: .hour, value: -22, to: now)!, updatedAt: nil)

        let pc17 = Comment(id: UUID(), postId: post3.id, authorId: userKartik.id, parentCommentId: pc16.id, content: "Built a lightweight tokenizer ourselves. Libraries had too much overhead for real-time rendering.", likes: 58, createdAt: calendar.date(byAdding: .hour, value: -21, to: now)!, updatedAt: nil)

        let pc18 = Comment(id: UUID(), postId: post3.id, authorId: userManisha.id, parentCommentId: nil, content: "This is BTS content I actually want to see. More of this please!", likes: 93, createdAt: calendar.date(byAdding: .hour, value: -20, to: now)!, updatedAt: nil)

        let pc19 = Comment(id: UUID(), postId: post3.id, authorId: userAisha.id, parentCommentId: nil, content: "How are you handling performance with large code files? Canvas with lots of text nodes?", likes: 44, createdAt: calendar.date(byAdding: .hour, value: -19, to: now)!, updatedAt: nil)

        let pc20 = Comment(id: UUID(), postId: post3.id, authorId: userKartik.id, parentCommentId: pc19.id, content: "Lazy rendering + only redrawing dirty regions. Still optimizing but it holds up well so far.", likes: 37, createdAt: calendar.date(byAdding: .hour, value: -18, to: now)!, updatedAt: nil)

        let pc21 = Comment(id: UUID(), postId: post3.id, authorId: userDevansh.id, parentCommentId: nil, content: "Will this be open source after launch? Would love to contribute.", likes: 66, createdAt: calendar.date(byAdding: .hour, value: -17, to: now)!, updatedAt: nil)

        let pc22 = Comment(id: UUID(), postId: post3.id, authorId: userKartik.id, parentCommentId: pc21.id, content: "Definitely planning a public repo post-beta. Stay tuned 🚀", likes: 49, createdAt: calendar.date(byAdding: .hour, value: -16, to: now)!, updatedAt: nil)


        // ---------- POST 4: Transformer from Scratch in Swift ----------

        let pc23 = Comment(id: UUID(), postId: post4.id, authorId: userKartik.id, parentCommentId: nil, content: "Accelerate is perfect for the matrix ops. BLAS routines are seriously fast on Apple Silicon.", likes: 55, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!, updatedAt: nil)

        let pc24 = Comment(id: UUID(), postId: post4.id, authorId: userAisha.id, parentCommentId: pc23.id, content: "Yes! vDSP for attention score computation is something I've been experimenting with.", likes: 38, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!, updatedAt: nil)

        let pc25 = Comment(id: UUID(), postId: post4.id, authorId: userManisha.id, parentCommentId: nil, content: "I'd love to collaborate on this. Swift ML projects are so rare.", likes: 47, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!, updatedAt: nil)

        let pc26 = Comment(id: UUID(), postId: post4.id, authorId: userDevansh.id, parentCommentId: nil, content: "Have you looked at MLX? Apple's new ML framework could pair well with this.", likes: 60, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!, updatedAt: nil)

        let pc27 = Comment(id: UUID(), postId: post4.id, authorId: userAisha.id, parentCommentId: pc26.id, content: "MLX is Python-first but there's a Swift binding in the works. Worth watching.", likes: 42, createdAt: calendar.date(byAdding: .day, value: -1, to: now)!, updatedAt: nil)


        // ---------- POST 5: Clean Architecture for SwiftUI ----------

        let pc28 = Comment(id: UUID(), postId: post5.id, authorId: userKartik.id, parentCommentId: nil, content: "How do you handle navigation in your architecture? That's always where things get messy for me.", likes: 58, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!, updatedAt: nil)

        let pc29 = Comment(id: UUID(), postId: post5.id, authorId: userDevansh.id, parentCommentId: pc28.id, content: "Coordinator pattern with a NavigationPath works really well. Keeps views completely decoupled.", likes: 44, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!, updatedAt: nil)

        let pc30 = Comment(id: UUID(), postId: post5.id, authorId: userManisha.id, parentCommentId: nil, content: "Do you use ViewModels or go full Observable with the domain layer directly?", likes: 36, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!, updatedAt: nil)

        let pc31 = Comment(id: UUID(), postId: post5.id, authorId: userDevansh.id, parentCommentId: pc30.id, content: "Observable domain objects directly in smaller apps. ViewModels for anything with complex state.", likes: 29, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!, updatedAt: nil)

        let pc32 = Comment(id: UUID(), postId: post5.id, authorId: userAisha.id, parentCommentId: nil, content: "This is the post I'm sharing with every junior dev I mentor. Bookmarked.", likes: 77, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!, updatedAt: nil)

        let pc33 = Comment(id: UUID(), postId: post5.id, authorId: userPriyanshu.id, parentCommentId: nil, content: "Would love to see how you structure your folder layout as a follow-up.", likes: 51, createdAt: calendar.date(byAdding: .day, value: -2, to: now)!, updatedAt: nil)

        self.comments = [
            c1,c2,c3,c4,c5,c6,c7,c8,
            c9,c10,c11,c12,c13,c14,c15,c16,
            c17,c18,c19,c20,c21,c22,c23,c24,
            c25,c26,c27,c28,c29,c30,c31,c32,
            c33,c34,c35,c36,c37,c38,c39,c40,
            // Post comments
            pc1,pc2,pc3,pc4,pc5,
            pc6,pc7,pc8,pc9,
            pc10,pc11,pc12,pc13,pc14,
            pc15,pc16,pc17,
            pc18,pc19,pc20,pc21,pc22,
            pc23,pc24,pc25,pc26,pc27,
            pc28,pc29,pc30,pc31,pc32,pc33
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Comment Likes
        // ──────────────────────────────────
        
        // Since Comment is commented out in DataModel, we use placeholder UUIDs
        let placeholderComment1 = UUID()
        let placeholderComment2 = UUID()
        
        self.commentLikes = [
            CommentLike(id: UUID(), commentId: placeholderComment1, userId: userKartik.id, createdAt: calendar.date(byAdding: .hour, value: -3, to: now)!),
            CommentLike(id: UUID(), commentId: placeholderComment1, userId: userPriyanshu.id, createdAt: calendar.date(byAdding: .hour, value: -2, to: now)!),
            CommentLike(id: UUID(), commentId: placeholderComment2, userId: userManisha.id, createdAt: calendar.date(byAdding: .hour, value: -1, to: now)!),
        ]
        
        // ──────────────────────────────────
        // MARK: Mock Recommendations
        // ──────────────────────────────────
        
        self.recommendations = [
            RecommendationModel(
                id: UUID(),
                title: "DP Squad",
                subtitle: "Be part of DP Squad and level up with fellow creators",
                imageURL: "https://api.dicebear.com/7.x/identicon/png?seed=dp",
                referenceId: communityCP.id,
                type: .community
            ),
            RecommendationModel(
                id: UUID(),
                title: "Apple Prep",
                subtitle: "Explore Apple Prep — a community built for collaboration",
                imageURL: "https://api.dicebear.com/7.x/identicon/png?seed=apple",
                referenceId: nil,
                type: .community
            ),
            RecommendationModel(
                id: UUID(),
                title: "Trending: SwiftUI Canvas Editor",
                subtitle: "See how the DevDen team built their code editor",
                imageURL: nil,
                referenceId: post3.id,
                type: .post
            ),
            RecommendationModel(
                id: UUID(),
                title: "Follow @aisha_r",
                subtitle: "ML engineer & competitive programmer with 50+ solved problems",
                imageURL: "https://api.dicebear.com/7.x/avataaars/png?seed=aisha",
                referenceId: userAisha.id,
                type: .user
            ),
        ]
//        let resource1 = Resource(
//            id: UUID(),
//            createdBy: userManisha.id,
//            title: "A2Z DSA Sheet",
//            source: "TakeUForward",
//            description: "Foundational Roadmap",
//            imageName: "tuf",
//            createdAt: now,
//            type: .practice,
//            upvotes: 2300,
//            comments: 173,
//            shares: 1100,
//            level: "Beginner → Intermediate",
//            topic: "Arrays, Patterns",
//            format: "Practice-driven",
//            
//            overViewDescription: "A complete step-by-step roadmap covering all essential DSA topics with curated problems to build strong problem-solving skills."
//        )
//
//        let resource2 = Resource(
//            id: UUID(),
//            createdBy: userKartik.id,
//            title: "Introduction to Algo",
//            source: "CLRS",
//            description: "Algorithmic Reference",
//            imageName: "Image 2",
//            createdAt: now,
//            type: .theory,
//            upvotes: 1200,
//            comments: 95,
//            shares: 400,
//            level: "Intermediate → Advanced",
//            topic: "Algorithms, Complexity",
//            format: "Theory",
//            
//            overViewDescription: "A foundational book that explains algorithms, complexity analysis, and problem-solving techniques used in computer science."
//        )
//
//        let resource3 = Resource(
//            id: UUID(),
//            createdBy: userPriyanshu.id,
//            title: "SwiftUI Full Course",
//            source: "Fundamentals of Swift",
//            description: "Learn SwiftUI from scratch",
//            imageName: "swift",
//            createdAt: now,
//            type: .video,
//            upvotes: 1600,
//            comments: 389,
//            shares: 870,
//            level: "Beginner",
//            topic: "SwiftUI, iOS Development",
//            format: "Video",
//            
//            overViewDescription: "A complete beginner-friendly course covering SwiftUI concepts, layouts, animations, and real-world iOS app development."
//        )
//
//        let resource4 = Resource(
//            id: UUID(),
//            createdBy: userPriyanshu.id,
//            title: "Arrays Reference",
//            source: "GeeksforGeeks",
//            description: "Fundamental DSA topic",
//            imageName: "gfg",
//            createdAt: now,
//            type: .video,
//            upvotes: 300,
//            comments: 60,
//            shares: 20,
//            level: "Beginner",
//            topic: "Arrays",
//            format: "Article",
//            
//            overViewDescription: "Covers all important array concepts including traversal, searching, sorting, and common interview patterns."
//        )
//
//        let resource5 = Resource(
//            id: UUID(),
//            createdBy: userManisha.id,
//            title: "A2Z DSA Sheet",
//            source: "TakeUForward",
//            description: "Foundational Roadmap",
//            imageName: "tuf",
//            createdAt: now,
//            type: .practice,
//            upvotes: 2300,
//            comments: 173,
//            shares: 1100,
//            level: "Beginner → Intermediate",
//            topic: "DSA, Patterns",
//            format: "Practice",
//            
//            overViewDescription: "Structured problem list designed to strengthen DSA fundamentals and improve coding interview preparation."
//        )
//
//        self.resources = [resource1, resource2, resource3, resource4, resource5]
    }
    
    // MARK: - Convenience Helpers
    
    /// Look up a user by their ID
    func user(for id: UUID) -> User? {
        users.first { $0.id == id }
    }
    
    /// Get all messages for a given conversation, sorted chronologically
    func messages(for conversationId: UUID) -> [Message] {
        messages
            .filter { $0.conversationId == conversationId }
            .sorted { $0.createdAt < $1.createdAt}
    }
    
    /// Get all members of a channel
    func members(of channelId: UUID) -> [ChannelMember] {
        channelMembers.filter { $0.channelId == channelId }
    }
    
    /// Get conversations for the current user (DMs and groups they participate in)
    func conversationsForCurrentUser() -> [Conversation] {
        let participatingIds = Set(
            conversationParticipants
                .filter { $0.userId == currentUser.id }
                .map { $0.conversationId }
        )
        return conversations.filter { participatingIds.contains($0.id) || $0.type == .channel }
    }
    
    /// Get all posts for a community
    func posts(for communityId: UUID) -> [PostModel] {
        posts.filter { $0.communityId == communityId }
    }
    
    /// Get trending posts
    var trendingPosts: [PostModel] {
        posts.filter { $0.isTrending }
    }
    
    /// Get reactions for a specific message
    func reactions(for messageId: UUID) -> [MessageReaction] {
        messageReactions.filter { $0.messageId == messageId }
    }
    
    /// Get friends of a specific user
    func friends(of userId: UUID) -> [User] {
        let friendIds = friends
            .filter { $0.userId == userId || $0.friendId == userId }
            .map { $0.userId == userId ? $0.friendId : $0.userId }
        return users.filter { friendIds.contains($0.id) }
    }
    
    /// Get pending friend requests for a user
    func pendingRequests(for userId: UUID) -> [FriendRequest] {
        friendRequests.filter { $0.receiverId == userId }
    }
    
    /// Conversations grouped by channel id
    var conversationsByChannel: [UUID: [Conversation]] {
        Dictionary(grouping: self.conversations.compactMap { convo in
            convo.channelId != nil ? convo : nil
        }, by: { convo in
            // Force unwrap is safe here because we filtered non-nil above
            convo.channelId!
        })
    }

    /// Active members count per channel (users with status == true)
    var activeMembersMap: [UUID: Int] {
        let userLookup: [UUID: User] = Dictionary(uniqueKeysWithValues: self.users.map { ($0.id, $0) })
        let membersByChannel: [UUID: [ChannelMember]] = Dictionary(grouping: self.channelMembers, by: { $0.channelId })
        
        return membersByChannel.mapValues { members in
            members.compactMap { userLookup[$0.userId] }
                .filter { $0.status } // status is Bool
                .count
        }
    }
    // MARK: - Messages

    func fetchMessages(for conversationId: UUID) -> [Message] {
        messages.filter { $0.conversationId == conversationId }
    }

    func sendMessage(_ text: String, in conversationId: UUID) {
//        let newMessage = Message(
//            id: UUID(),
//            conversationId: conversationId,
//            senderId: currentUserId,
//            text: text,
//            createdAt: Date()
//        )
        let newMessage = Message(id: UUID(), conversationId: conversationId, senderId: currentUser.id, content : text, createdAt: Date(),isDeleted: false)

        messages.append(newMessage)
        
        // Update the conversation's last message preview and timestamp
        if let index = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations[index].lastMessagePreview = text
            conversations[index].lastMessageAt = Date()
        }
    }
}

