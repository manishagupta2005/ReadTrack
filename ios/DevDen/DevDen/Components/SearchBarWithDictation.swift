//
//  SearchBarWithDictation.swift
//  DevDen
//
//  Created by Kartik Kaushik on 11/03/26.
//

import SwiftUI

// MARK: - Dictation Manager

//@MainActor
//@Observable
//final class DictationManager {
//
//    var isRecording = false
//    var permissionDenied = false
//    var transcript = ""
//
//    private let speechRecognizer = SFSpeechRecognizer(locale: .current)
//    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
//    private var recognitionTask: SFSpeechRecognitionTask?
//    private let audioEngine = AVAudioEngine()
//
//    func startRecording() {
//        SFSpeechRecognizer.requestAuthorization { status in
//            DispatchQueue.main.async {
//                guard status == .authorized else {
//                    self.permissionDenied = true
//                    return
//                }
//                self.beginSession()
//            }
//        }
//    }
//
//    private func beginSession() {
//        // Cancel any lingering task
//        recognitionTask?.cancel()
//        recognitionTask = nil
//
//        // Configure audio session
//        let audioSession = AVAudioSession.sharedInstance()
//        do {
//            try audioSession.setCategory(
//                .playAndRecord,
//                mode: .measurement,
//                options: [.duckOthers, .allowBluetooth]
//            )
//            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
//        } catch {
//            print("Audio session setup failed: \(error)")
//            return
//        }
//
//        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
//        guard let recognitionRequest else { return }
//        recognitionRequest.shouldReportPartialResults = true
//
//        let inputNode = audioEngine.inputNode
//        // Remove any previous tap before installing
//        inputNode.removeTap(onBus: 0)
//        
//        let recordingFormat = inputNode.outputFormat(forBus: 0)
//        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
//            self?.recognitionRequest?.append(buffer)
//        }
//
//        do {
//            audioEngine.prepare()
//            try audioEngine.start()
//        } catch {
//            print("AudioEngine failed to start: \(error)")
//            return
//        }
//
//        isRecording = true
//
//        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
//            DispatchQueue.main.async {
//                guard let self else { return }
//                if let result {
//                    self.transcript = result.bestTranscription.formattedString
//                }
//                if error != nil || result?.isFinal == true {
//                    self.stopRecording()
//                }
//            }
//        }
//    }
//
//    func stopRecording() {
//        guard isRecording else { return }
//        audioEngine.stop()
//        audioEngine.inputNode.removeTap(onBus: 0)
//        recognitionRequest?.endAudio()
//        recognitionRequest = nil
//        recognitionTask?.cancel()
//        recognitionTask = nil
//        isRecording = false
//
//        // Deactivate with notify so other audio sessions (e.g., PencilKit) can resume
//        try? AVAudioSession.sharedInstance().setActive(
//            false,
//            options: .notifyOthersOnDeactivation
//        )
//    }
//}

// MARK: - Glass Search Bar

struct GlassSearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search..."
    var onSubmit: (() -> Void)? = nil

//    @State private var dictation = DictationManager()
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 10) {
            
            Image(systemName: "magnifyingglass")
                .font(.caption)
                .frame(width: 20)
            
            TextField(placeholder, text: $text)
                .focused($isFocused)
                .foregroundStyle(.primary)
                .tint(.primary)
                .submitLabel(.search)
                .onSubmit { onSubmit?() }
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }
                .transition(.scale.combined(with: .opacity))
            }
            
        }
        .padding()
        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 34))
        
//        .onChange(of: dictation.transcript) { _, newValue in
//            if !newValue.isEmpty { text = newValue }
//        }
//        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isFocused)
//        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: text.isEmpty)
    }
}

