import SwiftUI

struct TopBarView: View {
    @Binding var isCheckVisible: Bool
    var body: some View {
        HStack(spacing: 10) {
            Button {
                print("back")
            } label: {
                Image(systemName: "chevron.left").font(.title3)
                    .padding(5)

            }

            .buttonStyle(.glass)
            .tint(.accentColor)

            Spacer()

            HStack(spacing: 20) {
                Button {
                    print("undo")
                } label: {
                    Image(systemName: "arrow.uturn.backward").font(.title3)
                }
                .glassEffect(.clear.interactive(true))

                Button {
                    print("redo")
                } label: {
                    Image(systemName: "arrow.uturn.forward").font(.title3)
                }
                .disabled(true)

                Button {
                    print("more")
                } label: {
                    Image(systemName: "ellipsis").font(.title3)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)

            .glassEffect(.clear.interactive(true), in: Capsule())
            if isCheckVisible {

                Button {
                    isCheckVisible.toggle()
                } label: {
                    Image(systemName: "checkmark")
                        .font(.title3)
                        .frame(width: 24, height: 34)
                        .contentShape(Circle())
                }
                .buttonStyle(.glassProminent)
                .tint(.accent)
            }
        }
        .tint(.primary)
        .padding(.horizontal)
        .padding(.top, 24)
    }
}
