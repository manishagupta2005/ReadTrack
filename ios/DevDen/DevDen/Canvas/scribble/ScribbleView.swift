//
//  MainDrawingView.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import SwiftUI
import PencilKit

struct ScribbleView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    var toolPicker: PKToolPicker
    var colorScheme: ColorScheme

    func makeUIView(context: Context) -> PKCanvasView {
        // Allows touch and Apple Pencil
        canvasView.drawingPolicy = .anyInput
        
        // don't comment it as it makes background usable instead of pure black one
        canvasView.isOpaque = false
        canvasView.backgroundColor = .clear
        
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

// no need for preview here, I can directly add this to main preview of canvas
