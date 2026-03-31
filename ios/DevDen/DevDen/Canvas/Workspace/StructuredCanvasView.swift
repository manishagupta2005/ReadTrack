//
//  StructuredCanvasView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 25/03/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct StructuredCanvasView: View {
    @State var document = StructuredDocument()
    @State private var showBlockPicker = false
    @State private var draggedBlock: StructuredBlock?
    @State private var selectedShapeType: ShapeType = .rectangle

    // Presentation & Export States
    @State private var isPresenting = false
    @State private var showShareSheet = false
    @State private var shareItems: [Any] = []
    @State private var showCodeSheet = false
    @State private var generatedCode: String = ""
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    // MARK: Title
                    TextField("Title", text: $document.title, axis: .vertical)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.primary)
                        .padding(.top, 24)
                        .padding(.bottom, 12)

                    // MARK: Blocks
                    VStack {
                        ForEach(document.blocks) { block in
                            structuredBlockView(for: block)
                                .id(block.id)
                                .transition(
                                    .asymmetric(
                                        insertion: .scale(scale: 0.95).combined(
                                            with: .opacity
                                        ).animation(
                                            .spring(
                                                response: 0.35,
                                                dampingFraction: 0.8
                                            )
                                        ),
                                        removal: .scale(scale: 0.95).combined(
                                            with: .opacity
                                        ).animation(
                                            .spring(
                                                response: 0.25,
                                                dampingFraction: 0.9
                                            )
                                        )
                                    )
                                )
                                .onDrag {
                                    draggedBlock = block
                                    return NSItemProvider(
                                        object: block.id.uuidString as NSString
                                    )
                                }
                                .onDrop(
                                    of: [.text],
                                    delegate: BlockDropDelegate(
                                        block: block,
                                        document: document,
                                        draggedBlock: $draggedBlock
                                    )
                                )
                        }
                    }

                    Spacer().frame(height: 300)
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, alignment: .top)
                .contentShape(Rectangle())
                .onTapGesture(count: 2) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8))
                    {
                        if let last = document.blocks.last, last.type == .text {
                            document.focusedBlockId = last.id
                        } else {
                            document.insertBlock(
                                .text,
                                after: document.focusedBlockId
                            )
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: document.focusedBlockId) { _, newId in
                if let newId {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(
                            .spring(response: 0.3, dampingFraction: 0.85)
                        ) {
                            proxy.scrollTo(newId, anchor: .center)
                        }
                    }
                }
            }
            .onReceive(
                NotificationCenter.default.publisher(for: .showBlockPicker)
            ) { _ in
                showBlockPicker = true
            }
            .overlay(alignment: .topTrailing) {
                if isPresenting {
                    Button {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isPresenting = false
                            document.focusedBlockId = nil
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                            .padding()
                    }
                }
            }
        }
        .toolbar(
            isPresenting ? .hidden : .visible,
            for: .navigationBar,
            .tabBar,
            .bottomBar
        )
        .sheet(isPresented: $showBlockPicker) {
            BlockPicker { type in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    document.insertBlock(type, after: document.focusedBlockId)
                }
                showBlockPicker = false
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showCodeSheet) {
            CodeExportView(code: generatedCode)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: shareItems)
        }
        // MARK: - Keyboard Toolbar
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                InputAccessoryBar(
                    onBold: { postFormatting(.toggleBold) },
                    onItalic: { postFormatting(.toggleItalic) },
                    onUnderline: { postFormatting(.toggleUnderline) },
                    onAlignLeft: { postFormatting(.alignLeft) },
                    onAlignCenter: { postFormatting(.alignCenter) },
                    onAlignRight: { postFormatting(.alignRight) },
                    onBullets: { postFormatting(.bullets) },
                    onNumbered: { postFormatting(.numbered) },
                    onIncreaseFontSize: { postFormatting(.increaseFontSize) },
                    onDecreaseFontSize: { postFormatting(.decreaseFontSize) },
                    onInsertBlock: { showBlockPicker = true }
                )
            }
        }
        // MARK: - Top Bar
        .toolbar { topBarItems }
        // MARK: - Bottom Bar
        .toolbar { bottomBarItems }
        .toolbar(.hidden, for: .tabBar)
    }
    // MARK: - Top Bar

    @ToolbarContentBuilder
    private var topBarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                NotificationCenter.default.post(
                    name: .undoTextEdits,
                    object: nil
                )
            } label: {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(document.focusedBlockId == nil)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                NotificationCenter.default.post(
                    name: .redoTextEdits,
                    object: nil
                )
            } label: {
                Image(systemName: "arrow.uturn.forward")
            }
            .disabled(document.focusedBlockId == nil)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button {
                    if let pdfURL = generatePDF() {
                        shareItems = [pdfURL]
                        showShareSheet = true
                    }
                } label: {
                    Label("Export to PDF", systemImage: "doc.richtext")
                }

                //                Button {
                //                    compileCode()
                //                    showCodeSheet = true
                //                } label: { Label("Generate Code", systemImage: "chevron.left.forwardslash.chevron.right") }

                Divider()

                Button {
                    if let img = generateSnapshot() {
                        shareItems = [img]
                        showShareSheet = true
                    }
                } label: {
                    Label("Share Snapshot", systemImage: "square.and.arrow.up")
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        isPresenting.toggle()
                        document.focusedBlockId = nil
                    }
                } label: {
                    Label(
                        isPresenting ? "Exit Present Mode" : "Present",
                        systemImage: isPresenting ? "play.slash" : "play.tv"
                    )
                }

                Divider()

                Button(
                    role: .destructive,
                    action: {
                        withAnimation(
                            .spring(response: 0.35, dampingFraction: 0.8)
                        ) {
                            document.blocks = [StructuredBlock(type: .text)]
                            document.title = ""
                            document.focusedBlockId = nil
                        }
                    }
                ) {
                    Label("Clear Workspace", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            if let focusedId = document.focusedBlockId,
                let focusedBlock = document.blocks.first(where: {
                    $0.id == focusedId
                }),
                focusedBlock.type != .codeSnippet
                    && focusedBlock.type != .nonLinear
            {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        document.focusedBlockId = nil
                        dismissKeyboard()
                    }
                } label: {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.glassProminent)
            }
        }
    }

    // MARK: - Bottom Bar

    @ToolbarContentBuilder
    private var bottomBarItems: some ToolbarContent {
        if focusedBlockIsShape {
            ToolbarItem(placement: .bottomBar) {
                HStack(spacing: 24) {
                    ForEach(ShapeType.allCases, id: \.self) { shape in
                        Button {
                            selectedShapeType = shape
                        } label: {
                            Image(systemName: iconFor(shape))
                                .font(.title2)
                                .foregroundStyle(
                                    selectedShapeType == shape
                                        ? .orange : .primary
                                )
                        }
                    }
                }
            }
        } else if !focusedBlockIsScribble {
            defaultBottomBarItems
        }
    }

    @ToolbarContentBuilder
    private var defaultBottomBarItems: some ToolbarContent {
        ToolbarItem(placement: .bottomBar) {
            HStack(spacing: 12) {
                Button {
                    compileCode()
                    showCodeSheet = true
                } label: {
                    Image(systemName: "apple.intelligence")
                }

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8))
                    {
                        document.insertBlock(
                            .codeSnippet,
                            after: document.focusedBlockId
                        )
                    }
                } label: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                }

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8))
                    {
                        document.insertBlock(
                            .scribble,
                            after: document.focusedBlockId
                        )
                    }
                } label: {
                    Image(systemName: "pencil.tip.crop.circle")
                }

                Button {
                    showBlockPicker = true
                } label: {
                    Image(systemName: "circle.on.square")
                }
            }
        }
        ToolbarItem(placement: .bottomBar) {
            Spacer()
        }
        ToolbarItem(placement: .bottomBar) {
            Button {

            } label: {
                Image(systemName: "message.badge.waveform")
            }
        }
    }

    private func iconFor(_ shape: ShapeType) -> String {
        switch shape {
        case .rectangle: return "rectangle"
        case .circle: return "circle"
        case .triangle: return "triangle"
        case .diamond: return "diamond"
        }
    }

    // MARK: - Block Router

    @ViewBuilder
    private func structuredBlockView(for block: StructuredBlock, overrideFocusedId: UUID? = nil) -> some View {
        let isFocused = (overrideFocusedId ?? document.focusedBlockId) == block.id
//        let isFocused = document.focusedBlockId == block.id

        Group {
            switch block.type {
            case .text:
                TextBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id },
                    onReturn: {
                        withAnimation(
                            .spring(response: 0.35, dampingFraction: 0.8)
                        ) {
                            document.insertBlock(.text, after: block.id)
                        }
                    },
                    onDelete: {
                        withAnimation(
                            .spring(response: 0.3, dampingFraction: 0.85)
                        ) {
                            document.deleteBlock(block.id)
                        }
                    }
                )

            case .codeSnippet:
                CodeBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )

            case .array:
                ArrayBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )

            case .buffer:
                BufferBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )

            case .table:
                TableBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )

            case .shape:
                ShapeBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id },
                    selectedShapeType: selectedShapeType
                )

            case .scribble:
                ScribbleBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )

            case .stepMarker:
                StepMarkerBlockView(
                    block: block,
                    stepNumber: document.stepNumber(for: block)
                )

            case .ifElse:
                IfElseBlockView(
                    block: block,
                    isFocused: isFocused,
                    focusedBlockId: document.focusedBlockId,
                    onFocus: { document.focusedBlockId = block.id },
                    onFocusSubBlock: { id in document.focusedBlockId = id }
                )

            case .loop:
                LoopBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )

            case .nonLinear:
                NonLinearBlockView(
                    block: block,
                    isFocused: isFocused,
                    onFocus: { document.focusedBlockId = block.id }
                )
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            document.focusedBlockId = block.id
        }
        .contextMenu {
            Button(role: .destructive) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    document.deleteBlock(block.id)
                }
            } label: {
                Label("Delete \(block.type.displayName)", systemImage: "trash")
            }
        }
        .padding(.vertical, 2)
    }

    // MARK: - Helpers

    private func postFormatting(_ command: FormattingCommand) {
        NotificationCenter.default.post(
            name: .structuredCanvasFormatting,
            object: command
        )
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }

    private var focusedBlockIsShape: Bool {
        guard let id = document.focusedBlockId,
            let block = document.blocks.first(where: { $0.id == id })
        else { return false }
        return block.type == .shape
    }

    private var focusedBlockIsScribble: Bool {
        guard let id = document.focusedBlockId,
            let block = document.blocks.first(where: { $0.id == id })
        else { return false }
        return block.type == .scribble
    }

    // MARK: - Exporters & Snapshot Generation

    @MainActor
    private func generateSnapshot() -> UIImage? {
        let renderer = ImageRenderer(content: exportableContent(focusedId: nil))
        renderer.scale = displayScale
        return renderer.uiImage
    }

    private func generatePDF() -> URL? {
        let renderer = ImageRenderer(content: exportableContent(focusedId: nil))
//        let renderer = ImageRenderer(content: exportableContent().unredacted())
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(
            "DevDen_Document_\(UUID().uuidString).pdf"
        )
        renderer.render { size, context in
            var box = CGRect(x: 0, y: 0, width: size.width, height: size.height)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else {
                return
            }
            pdf.beginPDFPage(nil)
            context(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
        }
        return url
    }

    private func compileCode() {
        var result = "// Generated via DevDen \n\n"
        for block in document.blocks {
            switch block.type {
            case .codeSnippet, .ifElse, .loop:
                result += block.code + "\n\n"
            case .text:
                let textualValue = String(block.attributedText.characters)
                if !textualValue.isEmpty {
                    result += "/* " + textualValue + " */\n\n"
                }
            case .array:
                let contents = block.arrayContent.values.filter { !$0.isEmpty }
                    .map { "\"\($0)\"" }.joined(separator: ", ")
                result += "let array = [\(contents)]\n\n"
            default: break
            }
        }
        generatedCode = result
    }

    @ViewBuilder
    private func exportableContent(focusedId: UUID? = nil) -> some View {
        VStack(spacing: 0) {
            Text(document.title.isEmpty ? "Untitled Document" : document.title)
                .font(.largeTitle.bold())
                .foregroundStyle(.primary)
                .padding(.top, 24)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 0) {
                ForEach(document.blocks) { block in
                    structuredBlockView(for: block, overrideFocusedId: focusedId)
                }
            }
        }
        .padding(40)
        .frame(width: 800)  // Render at massive high-res width
        .background(Color(UIColor.systemBackground))
    }
}

// MARK: - Drop Delegate

struct BlockDropDelegate: DropDelegate {
    let block: StructuredBlock
    let document: StructuredDocument
    @Binding var draggedBlock: StructuredBlock?

    func performDrop(info: DropInfo) -> Bool {
        draggedBlock = nil
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let dragged = draggedBlock,
            dragged.id != block.id,
            let fromIdx = document.blocks.firstIndex(where: {
                $0.id == dragged.id
            }),
            let toIdx = document.blocks.firstIndex(where: { $0.id == block.id })
        else { return }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            document.blocks.move(
                fromOffsets: IndexSet(integer: fromIdx),
                toOffset: toIdx > fromIdx ? toIdx + 1 : toIdx
            )
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
}

// MARK: - Notification

extension NSNotification.Name {
    static let structuredCanvasFormatting = NSNotification.Name(
        "StructuredCanvasFormatting"
    )
    static let showBlockPicker = NSNotification.Name("ShowBlockPicker")
}

// MARK: - Modals

struct CodeExportView: View {
    let code: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(code)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .navigationTitle("The Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button{
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        StructuredCanvasView()
    }
}
