import SwiftUI

struct CanvasNodeView: View {
    @Binding var element: CanvasElement
    @FocusState.Binding var focusedBox: UUID?
    
    var onNodeCreate: ((_ fromNodeId: UUID, _ position: CGPoint) -> Void)?
    var onNodeDelete: ((_ nodeId: UUID) -> Void)?
    
    @State private var selectionState: TextBoxSelectionState = .deselected
    @GestureState private var activeDragOffset: CGSize = .zero
    @GestureState private var elementDragOffset: CGSize = .zero
    
    @State private var inputText: String = ""
    @FocusState private var inputFocus: Bool
    
    private let nodeSize: CGFloat = 80
    private let handleSize: CGFloat = 16
    
    var isFocused: Bool { focusedBox == element.id }
    
    var nodeContent: NodeContent {
        get {
            if case .node(let content) = element.content { return content }
            return NodeContent(label: "0", subLabel: nil, isHighlighted: false, highlightColor: nil, connectors: [])
        }
        set {
            element.content = .node(newValue)
        }
    }
    
    var body: some View {
        let content = nodeContent
        
        ZStack {
            // Temporary Structural Link Line
            if activeDragOffset != .zero {
                Path { path in
                    path.move(to: CGPoint(x: nodeSize/2, y: nodeSize/2))
                    path.addLine(to: CGPoint(x: nodeSize/2 + activeDragOffset.width, y: nodeSize/2 + activeDragOffset.height))
                }
                .stroke(Color.primary.opacity(0.6), style: StrokeStyle(lineWidth: 2, dash: [5]))
            }
            
            // The Circle
            Circle()
                .fill(content.isHighlighted ? Color.accentColor : Color(UIColor.secondarySystemBackground))
                .overlay(
                    Circle().strokeBorder(
                        content.isHighlighted ? Color.accentColor.opacity(0.8) : Color.primary.opacity(0.3),
                        lineWidth: (selectionState == .selected || selectionState == .editing) ? 3 : 2
                    )
                )
                .contentShape(Circle())
                .frame(width: nodeSize, height: nodeSize)
                .shadow(color: Color.black.opacity(0.2), radius: 4, y: 2)
                .contextMenu {
                    Button(role: .destructive) {
                        onNodeDelete?(element.id)
                    } label: {
                        Label("Delete Node", systemImage: "trash")
                    }
                }
            
            // Text values
            VStack(spacing: 2) {
                Text(content.label)
                    .font(.headline.monospaced())
                    .foregroundColor(content.isHighlighted ? Color(UIColor.systemBackground) : .primary)
                    .multilineTextAlignment(.center)
                
                if let sub = content.subLabel, !sub.isEmpty {
                    Text(sub)
                        .font(.caption2.weight(.medium).monospaced())
                        .foregroundColor(content.isHighlighted ? Color(UIColor.systemBackground).opacity(0.8) : .secondary)
                }
            }
            
            // Structural Linker Handles
            if selectionState == .selected || selectionState == .editing {
                let radius = nodeSize / 2
                let angleDeg: [Double] = [45, 135, 225, 315]
                
                ForEach(angleDeg, id: \.self) { deg in
                    let angle = Angle(degrees: deg)
                    let xPos = radius * CGFloat(cos(angle.radians))
                    let yPos = radius * CGFloat(sin(angle.radians))
                    
                    SelectionHandleView(size: handleSize, strokeColor: .orange)
                        .offset(x: xPos, y: yPos)
                        .gesture(
                            DragGesture(coordinateSpace: .local)
                                .updating($activeDragOffset) { value, state, _ in
                                    state = value.translation
                                }
                                .onEnded { value in
                                    let targetPos = CGPoint(
                                        x: element.position.x + value.translation.width,
                                        y: element.position.y + value.translation.height
                                    )
                                    onNodeCreate?(element.id, targetPos)
                                }
                        )
                }
            }
            
            // Keyboard Trigger Element
            TextField("", text: $inputText)
                .focused($inputFocus)
                .opacity(0)
                .frame(width: 1, height: 1)
        }
        .frame(width: nodeSize, height: nodeSize)
        .position(
            x: element.position.x + elementDragOffset.width,
            y: element.position.y + elementDragOffset.height
        )
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if selectionState == .editing {
                    editorOverlayView(content: content)
                }
            }
        }
        .gesture(
            selectionState != .editing ?
            DragGesture()
                .updating($elementDragOffset) { value, state, _ in
                    state = value.translation
                }
                .onEnded { value in
                    element.position.x += value.translation.width
                    element.position.y += value.translation.height
                }
            : nil
        )
        .simultaneousGesture(
            TapGesture(count: 2).onEnded {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectionState = .editing
                    focusedBox = element.id
                    inputText = content.label
                    inputFocus = true
                }
            }
        )
        .simultaneousGesture(
            TapGesture().onEnded {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if selectionState == .deselected {
                        selectionState = .selected
                        focusedBox = element.id
                    } else if selectionState == .selected {
                        selectionState = .editing
                        focusedBox = element.id
                        inputText = content.label
                        inputFocus = true
                    }
                }
            }
        )
        .onChange(of: isFocused) { _, newValue in
            withAnimation(.easeInOut(duration: 0.2)) {
                if newValue {
                     if selectionState == .deselected { selectionState = .selected }
                } else {
                     selectionState = .deselected
                     inputFocus = false
                }
            }
        }
        .onChange(of: inputFocus) { _, focused in
            if !focused && selectionState == .editing {
                selectionState = .selected
            }
        }
        .onAppear {
            // enforce correct bounding
            element.size = CGSize(width: nodeSize, height: nodeSize)
        }
    }
    

    
    @ViewBuilder
    private func editorOverlayView(content: NodeContent) -> some View {
        HStack {
            TextField("Node Label", text: $inputText)
                .font(.body.monospaced())
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 150)
                .onSubmit {
                    handleUpdate()
                }
            
            Button("Update") {
                handleUpdate()
            }
            .buttonStyle(.borderedProminent)
            .disabled(inputText.isEmpty)
            
            Button {
                var c = content
                c.isHighlighted.toggle()
                element.content = .node(c)
            } label: {
                Image(systemName: content.isHighlighted ? "star.fill" : "star")
            }
            .buttonStyle(.bordered)
            .tint(content.isHighlighted ? .yellow : .gray)
            .clipShape(Circle())
            
            Spacer()
            
            Button {
                withAnimation(.easeInOut) {
                    selectionState = .selected
                    inputFocus = false
                }
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.bordered)
            .clipShape(Circle())
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }
    
    private func handleUpdate() {
        guard !inputText.isEmpty else { return }
        var c = nodeContent
        c.label = inputText
        element.content = .node(c)
        
        withAnimation(.easeInOut) {
            selectionState = .selected
            inputFocus = false
        }
    }
}

