import Foundation
import SwiftUI
import Combine

// MARK: - Scan State
enum ScanState: Equatable {
    case idle
    case previewing        // User sees photo + Analyze button before analysis
    case processing(AnalysisPhase)  // Two-phase loading
    case result(ErrorAnalysisResult)
    case error(String)

    static func == (lhs: ScanState, rhs: ScanState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.previewing, .previewing): return true
        case (.processing(let a), .processing(let b)):   return a == b
        case (.result(let a), .result(let b)):           return a.id == b.id
        case (.error(let a), .error(let b)):             return a == b
        default: return false
        }
    }
}

// MARK: - ViewModel
@MainActor
class ErrorScannerViewModel: ObservableObject {
    @Published var scanState: ScanState = .idle
    @Published var selectedImage: UIImage?

    private let service = ErrorAnalysisService()

    /// Sets the image and shows preview — user must tap Analyze to start.
    func setImageForPreview(_ image: UIImage) {
        let normalized = image.normalizedOrientation()
        selectedImage = normalized
        withAnimation(.easeInOut(duration: 0.25)) {
            scanState = .previewing
        }
    }

    /// Called when user taps Analyze on preview — starts the two-phase analysis.
    func startAnalysis() {
        guard let image = selectedImage else { return }
        scanState = .processing(.extractingText)

        Task {
            // Wire up phase change callback
            await service.setPhaseCallback { [weak self] phase in
                Task { @MainActor in
                    guard let self = self else { return }
                    withAnimation(.easeInOut(duration: 0.3)) {
                        self.scanState = .processing(phase)
                    }
                }
            }

            do {
                let result = try await service.analyzeError(from: image)
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    scanState = .result(result)
                }
            } catch {
                withAnimation(.easeInOut(duration: 0.3)) {
                    scanState = .error(error.localizedDescription)
                }
            }
        }
    }

    func reset() {
        withAnimation(.easeInOut(duration: 0.25)) {
            scanState = .idle
            selectedImage = nil
        }
    }
}
