//
//  MainDrawingView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import PencilKit

struct DrawingCanvas: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    var toolPicker: PKToolPicker
    var colorScheme: ColorScheme

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput // Allows touch and Apple Pencil
        
        // Connect the tool picker to the canvas
        toolPicker.addObserver(canvasView)
        
        
        // don't touch this shit!
        toolPicker.overrideUserInterfaceStyle = (colorScheme == .dark) ? .dark : .light
        if (canvasView.window?.windowScene) != nil {
            toolPicker.setVisible(true, forFirstResponder: canvasView)
            canvasView.becomeFirstResponder()
        } else {
            toolPicker.setVisible(true, forFirstResponder: canvasView)
            canvasView.becomeFirstResponder()
        }
        
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        // Keep the tool picker in sync with color scheme changes and yeah don't touch this one too!!!
        toolPicker.overrideUserInterfaceStyle = (colorScheme == .dark) ? .dark : .light
    }
}


struct MainDrawingView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var toolPicker = PKToolPicker()
    @State private var canvasView = PKCanvasView()
    @State private var showOptions = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            DrawingCanvas(canvasView: $canvasView, toolPicker: toolPicker, colorScheme: colorScheme)
                .ignoresSafeArea()

            Button("Options") {
                showOptions = true
            }
            .padding()
            .buttonStyle(.borderedProminent)
        }
        .onChange(of: colorScheme) { _, newScheme in
            let pickerStyle: UIUserInterfaceStyle = (newScheme == .dark) ? .dark : .light
            toolPicker.overrideUserInterfaceStyle = pickerStyle
        }
    }
}

#Preview {
    MainDrawingView()
}
