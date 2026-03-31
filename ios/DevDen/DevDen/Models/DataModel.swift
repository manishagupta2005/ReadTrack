//
//  DataModel.swift
//  DevDen
//
//  Created by devansh pratap singh on 05/03/26.
//

import Foundation

// MARK: - User
struct AppSession{
    private var currentUserId: UUID
}

struct User: Codable, Identifiable {
    let id: UUID
    var name:String
    var username: String
    var email: String
    var passwordHash: String
    var avatarURL: String?
    var bio: String?
    var status: Bool
    var createdAt: Date
    var updatedAt: Date
    
}


// MARK: - Channel (Community)

struct Channel: Codable, Identifiable {
    let id: UUID
    var avatar: String?
    var name: String
    var description: String?
    var ownerId: UUID
    var createdBy: UUID
    var createdAt: Date
    var members: [UUID]
}


// MARK: - Channel Members

enum ChannelRole: String, Codable {
    case owner
    case admin
    case member
}

struct ChannelMember: Codable, Identifiable {
    let id: UUID
    var channelId: UUID
    var userId: UUID
    var role: ChannelRole
    var joinedAt: Date
}


// MARK: - Conversations (Groups / Channels / DMs)

enum ConversationType: String, Codable {
    case channel
    case group
    case direct
}

struct Conversation: Codable, Identifiable, Hashable{
    let id: UUID
    var type: ConversationType
    var channelId: UUID?
    var title: String?
    var avatar: String?
    var createdBy: UUID
    var createdAt: Date
    var lastMessageAt: Date?
    var lastMessagePreview: String?
    var lastMessageSenderId: UUID
}


// MARK: - Conversation Participants

struct ConversationParticipant: Codable, Identifiable {
    let id: UUID
    var conversationId: UUID
    var userId: UUID
    var joinedAt: Date
}


// MARK: - Message

struct Message: Codable, Identifiable {
    let id: UUID
    var conversationId: UUID
    var senderId: UUID
    var content: String
    var mediaURL: String?
    var createdAt: Date
    var editedAt: Date?
    var isDeleted: Bool
}


// MARK: - Message Reaction

struct MessageReaction: Codable, Identifiable {
    let id: UUID
    var messageId: UUID
    var userId: UUID
    var emoji: String
    var createdAt: Date
}


// MARK: - Message Read Receipts

struct MessageReadReceipt: Codable, Identifiable {
    let id: UUID
    var messageId: UUID
    var userId: UUID
    var readAt: Date
}


// MARK: - Friend System

struct FriendRequest: Codable, Identifiable {
    let id: UUID
    var senderId: UUID
    var receiverId: UUID
    var createdAt: Date
}

struct Friend: Codable, Identifiable {
    let id: UUID
    var userId: UUID
    var friendId: UUID
    var createdAt: Date
}



// MARK: - Priyanshu's Part


// MARK: - Post

struct PostModel: Codable, Identifiable, Hashable{
    let id: UUID
    var authorId: UUID
    var communityId: UUID?
    
    
    var title: String
    var description: String
    var mediaURL: String?
    
    var upvotes: Int
    var commentsCount: Int
    var shares: Int
    
    var isTrending: Bool
    
    var createdAt: Date
    var updatedAt: Date?
    
    var type: String
}


// MARK: - Post Media (multiple images/videos)

enum MediaType: String, Codable {
    case image
    case video
    case gif
}

struct PostMedia: Codable, Identifiable {
    let id: UUID
    var postId: UUID
    var mediaURL: String
    var mediaType: MediaType
}


// MARK: - Post Votes (Reddit style)

enum VoteType: String, Codable {
    case upvote
    case downvote
}

struct PostVote: Codable, Identifiable {
    let id: UUID
    var postId: UUID
    var userId: UUID
    var voteType: VoteType
    var createdAt: Date
}


// MARK: - Comment

struct Comment: Codable, Identifiable {
    let id: UUID
    var postId: UUID
    var authorId: UUID
    
    var parentCommentId: UUID?
    
    var content: String
    
    var likes: Int
    
    var createdAt: Date
    var updatedAt: Date?
}
//struct Comment: Codable, Identifiable {
//    let id: UUID
//    var postId: UUID
//    var authorId: UUID
//    
//    var parentCommentId: UUID?
//    
//    var content: String
//    
//    var likes: Int
//    
//    var createdAt: Date
//    var updatedAt: Date?
//} 


// MARK: - Comment Like

struct CommentLike: Codable, Identifiable {
    let id: UUID
    var commentId: UUID
    var userId: UUID
    var createdAt: Date
}


// MARK: - Community (Discoverable)

struct Community: Codable, Identifiable {
    let id: UUID
    var name: String
    var description: String
    var iconURL: String?
    
    var memberCount: Int
    
    var createdBy: UUID
    var createdAt: Date
}


// MARK: - Recommendations (For You Page)

enum RecommendationType: String, Codable {
    case post
    case community
    case user
}

struct RecommendationModel: Codable, Identifiable {
    let id: UUID
    var title: String
    var subtitle: String
    var imageURL: String?
    
    var referenceId: UUID?
    
    var type: RecommendationType
}


// MARK: Manisha's Part

// MARK: - Resources

enum ResourceType: String, Codable, CaseIterable {
    case practice = "Practice"
    case theory = "Theory"
    case video = "Videos"
}

struct Resource: Codable, Identifiable {
    let id: UUID
    let createdBy: UUID
    var title: String
    var source: String
    let description: String
    
    var imageName: String
    let createdAt: Date
    let type: ResourceType
    
    let upvotes: Int
    let comments: Int
    let shares: Int
    
    // resource over view
    
    var level: String?
    var topic: String?
    var format: String?
    var overViewDescription: String?
    var link: String?
}
