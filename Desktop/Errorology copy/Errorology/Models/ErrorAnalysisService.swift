import Foundation
import UIKit
import Vision
import CoreGraphics

// MARK: - AI Analysis Result Model
struct ErrorAnalysisResult: Identifiable {
    let id = UUID()
    let errorName: String
    let category: String
    let reason: String
    let solution: String
    let detectedText: String
    let matchedErrorId: String?
    let language: String
    let aiExplanation: String

    var matchedErrorItem: ErrorItem? {
        guard let matchedErrorId = matchedErrorId else { return nil }
        return ErrorData.allErrors.first { $0.id == matchedErrorId }
    }
}

// MARK: - Analysis Phase (for two-phase loading UI)
enum AnalysisPhase: Sendable, Equatable {
    case extractingText      // "Reading your photo..."
    case classifyingError    // "Identifying the error..."
}

// MARK: - Error Analysis Service
/// Orchestrates the full scan pipeline: OCR → AI Classification → Result.
/// Uses `TextExtractor` for OCR and `ErrorClassifier` for Claude API classification.
actor ErrorAnalysisService {

    enum AnalysisError: LocalizedError {
        case invalidImage
        case noTextDetected

        var errorDescription: String? {
            switch self {
            case .invalidImage: return "Could not process the image."
            case .noTextDetected: return "No error text was detected in the image."
            }
        }
    }

    private let textExtractor = TextExtractor()
    private let errorClassifier = ErrorClassifier()

    /// Callback to update the UI with the current analysis phase.
    /// Set by the ViewModel before calling `analyzeError`.
    var onPhaseChange: (@Sendable (AnalysisPhase) -> Void)?

    /// Sets the phase change callback (called from the ViewModel).
    func setPhaseCallback(_ callback: @escaping @Sendable (AnalysisPhase) -> Void) {
        onPhaseChange = callback
    }

    func analyzeError(from image: UIImage) async throws -> ErrorAnalysisResult {
        // Phase 1: OCR
        onPhaseChange?(.extractingText)
        let extracted: String
        do {
            extracted = try await textExtractor.extractText(from: image)
        } catch is TextExtractionError {
            throw AnalysisError.noTextDetected
        }

        guard !extracted.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AnalysisError.noTextDetected
        }

        // Phase 2: AI Classification
        onPhaseChange?(.classifyingError)
        let classification = try await errorClassifier.classifyError(from: extracted)

        // Build result with fix tips from the matched error if available
        let matchedItem = classification.matchedErrorItem
        let solution = matchedItem?.fixTips.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")
            ?? "1. Try a clearer photo with better lighting.\n2. Make sure the error message is fully visible.\n3. Crop to show only the error text.\n4. Browse our error library to find it manually."

        let category: String
        if let item = matchedItem {
            category = item.category.rawValue
        } else {
            category = "Unknown"
        }

        return ErrorAnalysisResult(
            errorName: classification.errorType,
            category: category,
            reason: matchedItem?.definition ?? classification.explanation,
            solution: solution,
            detectedText: extracted,
            matchedErrorId: classification.matchedErrorId,
            language: classification.language,
            aiExplanation: classification.explanation
        )
    }
}

// MARK: - UIImage Orientation Normalization
extension UIImage {
    func normalizedOrientation() -> UIImage {
        guard imageOrientation != .up else { return self }
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        draw(in: CGRect(origin: .zero, size: size))
        let result = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result ?? self
    }
}

// MARK: - CGImagePropertyOrientation Mapping
extension CGImagePropertyOrientation {
    init(_ uiOrientation: UIImage.Orientation) {
        switch uiOrientation {
        case .up:            self = .up
        case .upMirrored:    self = .upMirrored
        case .down:          self = .down
        case .downMirrored:  self = .downMirrored
        case .left:          self = .left
        case .leftMirrored:  self = .leftMirrored
        case .right:         self = .right
        case .rightMirrored: self = .rightMirrored
        @unknown default:    self = .up
        }
    }
}
