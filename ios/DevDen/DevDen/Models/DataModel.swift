//
//  DataModel.swift
//  DevDen
//
//  Created by devansh pratap singh on 05/03/26.
//

import Foundation

// MARK: - User

struct User: Codable, Identifiable {
    let id: String
    var username: String
    var email: String
    var passwordHash: String
    var avatarURL: String?
    var bio: String?
    var status: String
    var createdAt: Date
    var updatedAt: Date
    
}


// MARK: - Channel (Community)

struct Channel: Codable, Identifiable {
    let id: String
    var name: String
    var description: String?
    var ownerId: String
    var createdBy: String
    var createdAt: Date
}


// MARK: - Channel Members

enum ChannelRole: String, Codable {
    case owner
    case admin
    case member
}

struct ChannelMember: Codable, Identifiable {
    let id: String
    var channelId: String
    var userId: String
    var role: ChannelRole
    var joinedAt: Date
}


// MARK: - Conversations (Groups / Channels / DMs)

enum ConversationType: String, Codable {
    case channel
    case group
    case direct
}

struct Conversation: Codable, Identifiable {
    let id: String
    var type: ConversationType
    var channelId: String?
    var title: String?
    var createdBy: String
    var createdAt: Date
    var lastMessageAt: Date?
}


// MARK: - Conversation Participants

struct ConversationParticipant: Codable, Identifiable {
    let id: String
    var conversationId: String
    var userId: String
    var joinedAt: Date
}


// MARK: - Message

struct Message: Codable, Identifiable {
    let id: String
    var conversationId: String
    var senderId: String
    var content: String?
    var mediaURL: String?
    var createdAt: Date
    var editedAt: Date?
    var isDeleted: Bool
}


// MARK: - Message Reaction

struct MessageReaction: Codable, Identifiable {
    let id: String
    var messageId: String
    var userId: String
    var emoji: String
    var createdAt: Date
}


// MARK: - Message Read Receipts

struct MessageReadReceipt: Codable, Identifiable {
    let id: String
    var messageId: String
    var userId: String
    var readAt: Date
}


// MARK: - Friend System

struct FriendRequest: Codable, Identifiable {
    let id: String
    var senderId: String
    var receiverId: String
    var createdAt: Date
}

struct Friend: Codable, Identifiable {
    let id: String
    var userId: String
    var friendId: String
    var createdAt: Date
}


// MARK: - Priyanshu's Part


// MARK: - Post

struct PostModel: Codable, Identifiable {
    let id: String
    var authorId: String
    var communityId: String?
    
    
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
    let id: String
    var postId: String
    var mediaURL: String
    var mediaType: MediaType
}


// MARK: - Post Votes (Reddit style)

enum VoteType: String, Codable {
    case upvote
    case downvote
}

struct PostVote: Codable, Identifiable {
    let id: String
    var postId: String
    var userId: String
    var voteType: VoteType
    var createdAt: Date
}


// MARK: - Comment

//struct Comment: Codable, Identifiable {
//    let id: UUID
//    var postId: String
//    var authorId: String
//    
//    var parentCommentId: String?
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
    let id: String
    var commentId: String
    var userId: String
    var createdAt: Date
}


// MARK: - Community (Discoverable)

struct Community: Codable, Identifiable {
    let id: String
    var name: String
    var description: String
    var iconURL: String?
    
    var memberCount: Int
    
    var createdBy: String
    var createdAt: Date
}


// MARK: - Recommendations (For You Page)

enum RecommendationType: String, Codable {
    case post
    case community
    case user
}

struct RecommendationModel: Codable, Identifiable {
    let id: String
    var title: String
    var subtitle: String
    var imageURL: String?
    
    var referenceId: String?
    
    var type: RecommendationType
}

// MARK: Manisha's Part
// MARK: Resources

//struct Resource: Codable, Identifiable {
//    let id: String
//    let createdBy: String
//    let title: String
//    let description: String
//    let mediaURL: String?
//    let createdAt: Date
//}
