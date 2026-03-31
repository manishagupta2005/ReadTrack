import SwiftUI

// MARK: - Formatters (Shared & Optimized)
// Creating DateFormatters is expensive. By making them static, they are only created once.
fileprivate enum Formatters {
    static let groupDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()
    
    static let bubbleTimeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f
    }()
}

// MARK: - Message Group
struct MessageGroup: Identifiable {
    let id: String
    let messages: [Message]
    var dateLabel: String { id }
}

// MARK: - Main View
struct ChatDetailView: View {
    @State var conversation: Conversation
    @Environment(DataStore.self) private var dataStore
    
    @State private var messageText: String = ""
    @State private var showChannelInfo = false

    // MARK: - Derived data
    private var messages: [Message] {
        dataStore.messages(for: conversation.id)
            .sorted { $0.createdAt < $1.createdAt }
    }

    private var groupedMessages: [MessageGroup] {
        let calendar = Calendar.current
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
                label = Formatters.groupDateFormatter.string(from: msg.createdAt)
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

    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(groupedMessages) { group in
                            DatePill(label: group.dateLabel)
                                .padding(.vertical, 12)
                            
                            MessageGroupView(group: group, currentUserId: dataStore.currentUserId)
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

            ChatInputBar(messageText: $messageText) {
                sendMessage()
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
                    // Centre — avatar + name
                    ToolbarItem(placement: .principal) {
                        Button {
                            // CHANGED: Now we just check if a channelId exists
                            if conversation.channelId != nil {
                                showChannelInfo = true
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(conversation.title ?? "Chat")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                
                                // Show the chevron only if it belongs to a channel
                                if conversation.channelId != nil {
                                    Image(systemName: "chevron.down")
                                        .font(.caption)
                                        .foregroundStyle(.gray)
                                }
                            }
                        }
                    }
                    

            ToolbarItem(placement: .navigationBarTrailing) {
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
                // MARK: - The Connected Sheet
                .sheet(isPresented: $showChannelInfo) {
                    // CHANGED: Safely unwrap the channelId directly
                    if let channelId = conversation.channelId,
                       let activeChannel = dataStore.channels.first(where: { $0.id == channelId }) {
                        
                        ChannelInfo(channel: activeChannel) { selectedConvo in
                            self.conversation = selectedConvo
                        }
                        .presentationDetents([.large])
                        
                    } else {
                        Text("Error: Channel not found.")
                    }
                }
     
    }

    // MARK: - Send Action
    private func sendMessage() {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        dataStore.sendMessage(trimmed, in: conversation.id)
        messageText = ""
    }
}

// MARK: - Extracted Subviews

struct MessageGroupView: View {
    let group: MessageGroup
    let currentUserId: UUID
    
    var body: some View {
        ForEach(group.messages) { msg in
            MessageBubble(
                message: msg,
                isMe: msg.senderId == currentUserId
            )
            .id(msg.id)
        }
    }
}

struct DatePill: View {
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

struct ChatInputBar: View {
    @Binding var messageText: String
    @FocusState private var isInputFocused: Bool
    var onSend: () -> Void
    
    var body: some View {

        HStack(spacing: 12) {
            // Plus Button
//            Button { } label: {
//                Image(systemName: "plus")
//                    .font(.title3.weight(.semibold))
//                    .frame(width: 44, height: 44)
//                    .background(.quaternary, in: Circle()) // Replaced glassEffect for standard build
//            }

            // Text Field Pill
            HStack(spacing: 8) {
                TextField("Message", text: $messageText)
                    .focused($isInputFocused)
                    .font(.body)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .onSubmit { onSend() }
                
                // Mic / Send Button
                Group {
                    if messageText.isEmpty {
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
            }
            .padding(.horizontal, 14)
            .background(Color.secondary.opacity(0.1))
            .contentShape(Capsule())
            .onTapGesture {
                isInputFocused = true
            }
            .clipShape(Capsule())


            Button {  } label: {
                Image(systemName: "pencil")
                    .font(.callout.weight(.semibold))
                    .frame(width: 44, height: 44)
                    .background(.quaternary, in: Circle())
            }


            Button {  } label: {
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.orange.opacity(0.8), in: Circle())
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: Message
    let isMe: Bool

    private var timeString: String {
        Formatters.bubbleTimeFormatter.string(from: message.createdAt)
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

// MARK: - Preview Wrapper (Shows in Sheet)
struct ChatDetailPreviewWrapper: View {
    @State private var isSheetPresented = true
    
    var body: some View {
        VStack {
            Button("Open Chat Sheet") {
                isSheetPresented = true
            }
            .buttonStyle(.borderedProminent)
        }
        .sheet(isPresented: $isSheetPresented) {
            NavigationStack {
                ChatDetailView(conversation: Conversation(
                    id: UUID(),
                    type: .direct,
                    channelId: nil,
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
            .presentationDetents([.large]) // Optional: controls sheet sizing
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ChatDetailView(conversation: Conversation(
            id: UUID(),
            type: .direct,
            channelId: nil,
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
