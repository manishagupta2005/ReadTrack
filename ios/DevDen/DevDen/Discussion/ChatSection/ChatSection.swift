//
//  ChatDetailView.swift
//  DevDen
//

import SwiftUI

// MARK: - Message Group
private struct MessageGroup: Identifiable {
    let id: String
    let messages: [Message]
    var dateLabel: String { id }
}

// MARK: - Main View
struct ChatDetailView: View {
    let conversation: Conversation

    @Environment(DataStore.self) private var dataStore
    @State private var messageText: String = ""
    @FocusState private var isInputFocused: Bool

    // MARK: - Derived data
    private var messages: [Message] {
        dataStore.messages(for: conversation.id)
            .sorted { $0.createdAt < $1.createdAt }
    }

    private var groupedMessages: [MessageGroup] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        var groups: [MessageGroup] = []
        var currentLabel: String? = nil
        var currentMsgs: [Message] = []

        for msg in messages {
            let label: String
            if calendar.isDateInToday(msg.createdAt) {
                label = "Today"
            } else if calendar.isDateInYesterday(msg.createdAt) {
                label = "Yesterday"
            } else {
                label = formatter.string(from: msg.createdAt)
            }

            if currentLabel == label {
                currentMsgs.append(msg)
            } else {
                if let cl = currentLabel {
                    groups.append(MessageGroup(id: cl, messages: currentMsgs))
                }
                currentLabel = label
                currentMsgs = [msg]
            }
        }
        if let cl = currentLabel {
            groups.append(MessageGroup(id: cl, messages: currentMsgs))
        }
        return groups
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(groupedMessages) { group in
                            DatePill(label: group.dateLabel)
                                .padding(.vertical, 12)
                            
                            // Passing only the necessary data to the sub-struct
                            MessageListView(messages: group.messages, currentUserId: dataStore.currentUserId)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                .onAppear {
                    if let last = messages.last {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
                .onChange(of: messages.count) {
                    if let last = messages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            ChatInputBar(
                text: $messageText,
                isFocused: $isInputFocused,
                onSend: sendMessage
            )
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                ChatHeaderTitle(title: conversation.title, avatar: conversation.avatar)
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                ChatMenu()
            }
        }
    }

    private func sendMessage() {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        dataStore.sendMessage(trimmed, in: conversation.id)
        messageText = ""
    }
}

struct MessageBubble: View {
    let message: Message
    let isMe: Bool

    private var timeString: String {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f.string(from: message.createdAt)
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            if isMe { Spacer(minLength: 60) }

            VStack(alignment: isMe ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.body)
                    .foregroundStyle(isMe ? .white : .primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isMe ? Color.orange : Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                Text(timeString)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(isMe ? .trailing : .leading, 4)
            }

            if !isMe { Spacer(minLength: 60) }
        }
        .padding(.vertical, 3)
        .padding(isMe ? .trailing : .leading, 12)
    }
}

private struct DatePill: View {
    let label: String
    
    var body: some View {
        Text(label)
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 5)
            .background(.quaternary)
            .clipShape(Capsule())
            .frame(maxWidth: .infinity)
    }
}

private struct MessageListView: View {
    let messages: [Message]
    let currentUserId: UUID?
    
    var body: some View {
        ForEach(messages) { msg in
            MessageBubble(
                message: msg,
                isMe: msg.senderId == currentUserId
            )
            .id(msg.id)
        }
    }
}

private struct ChatInputBar: View {
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    let onSend: () -> Void
    
    var body: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                Button { /* Action */ } label: {
                    Image(systemName: "plus")
                        .font(.title3.weight(.semibold))
                        .frame(width: 44, height: 44)
                }
                .glassEffect(.regular.interactive(), in: .circle)

                HStack(spacing: 8) {
                    TextField("Message", text: $text)
                        .focused($isFocused)
                        .font(.body)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .onSubmit { onSend() }
                    
                    if text.isEmpty {
                        Button { } label: {
                            Image(systemName: "mic")
                                .foregroundStyle(.secondary)
                                .frame(width: 30, height: 44)
                        }
                    } else {
                        Button { onSend() } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.orange)
                                .frame(width: 30, height: 44)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .contentShape(Capsule())
                .onTapGesture { isFocused = true }
                .glassEffect(.regular, in: .capsule)

                Button { /* Action */ } label: {
                    Image(systemName: "pencil")
                        .font(.callout.weight(.semibold))
                        .frame(width: 44, height: 44)
                }
                .glassEffect(.regular.interactive(), in: .circle)

                Button { /* Action */ } label: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .glassEffect(.regular.tint(.orange).interactive(), in: .circle)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }
}

private struct ChatHeaderTitle: View {
    let title: String?
    let avatar: String?
    
    var body: some View {
        HStack(spacing: 8) {
            AvatarView(urlString: avatar)
                .overlay(alignment: .bottomTrailing) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 9, height: 9)
                        .offset(x: 1, y: 1)
                }
            Text(title ?? "Chat")
                .font(.headline)
        }
    }
}

private struct ChatMenu: View {
    var body: some View {
        Menu {
            Button("View Profile", systemImage: "person") {}
            Button("Mute Notifications", systemImage: "bell.slash") {}
            Button("Search", systemImage: "magnifyingglass") {}
            Button("Clear Chat", systemImage: "trash") {}
            Button("Delete Conversation", systemImage: "xmark.bin", role: .destructive) {}
        } label: {
            Image(systemName: "ellipsis")
                .foregroundStyle(.primary)
        }
    }
}
// MARK: - Preview

#Preview {
    NavigationStack {
        ChatDetailView(conversation: Conversation(
            id: UUID(),
            type: .direct,
            title: "Manisha",
            avatar: nil,
            createdBy: UUID(),
            createdAt: Date(),
            lastMessageAt: Date(),
            lastMessagePreview: "Hey!",
            lastMessageSenderId: UUID()
        ))
        .environment(DataStore())
    }
}

