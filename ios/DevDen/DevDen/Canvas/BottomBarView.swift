import SwiftUI

struct BottomBarView: View {
    @Binding var isCheckVisible: Bool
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
                    print("Character box tapped")
                } label: {
                    Image(systemName: "character.textbox")
                        .font(.title2)
                }

                Button {
                    isCheckVisible = true
                    print("code snippet tapped")
                } label: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.title2)
                }

                Button {
                    isCheckVisible = true
                    print("elements tapped")
                } label: {
                    Image(systemName: "square.on.circle")
                        .font(.title2)
                }

                Button {
                    isCheckVisible = true
                    print("Draw tapped")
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
                print("session tapped")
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
