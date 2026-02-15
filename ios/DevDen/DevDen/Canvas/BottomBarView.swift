import SwiftUI

struct BottomBarView: View {
    
    @Binding var isCheckVisible: Bool
    @Binding var isScribbleMode: Bool
    @Binding var isTextBoxMode: Bool
    @Binding var isSnippetMode: Bool
    @Binding var isElementsMode: Bool
    @Binding var isSessionChatMode: Bool
    
    var body: some View {
        HStack {
            Button {
                isCheckVisible = true
                print("Apple Intelligence tapped")
            } label: {
                Image(systemName: "apple.intelligence")
                    .font(.title2)
                    .padding(.vertical, 5)
            }
            .buttonStyle(.glass)

            Spacer()

            HStack(spacing: 10) {
                Button {
                    isCheckVisible = true
                    isTextBoxMode = true
                } label: {
                    Image(systemName: "character.textbox")
                        .font(.title2)
                }

                Button {
                    isCheckVisible = true
                    isSnippetMode = true
                } label: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.title2)
                }

                Button {
                    isCheckVisible = true
                    isElementsMode = true
                } label: {
                    Image(systemName: "square.on.circle")
                        .font(.title2)
                }

                Button {
                    isCheckVisible = true
                    isScribbleMode = true
                } label: {
                    Image(systemName: "pencil.and.scribble")
                        .font(.title2)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .glassEffect(.clear.interactive(true), in: Capsule())

            Spacer().frame(width: 60)

            Spacer()

            Button {
                isCheckVisible = true
                isSessionChatMode = true
            } label: {
                Image(systemName: "message.badge.waveform")
                    .font(.title2)
                    .padding(.vertical, 5)
            }
            .buttonStyle(.glass)
        }
        .padding(.horizontal)
        .padding(.bottom, 24)
        .tint(.primary)
    }
}

