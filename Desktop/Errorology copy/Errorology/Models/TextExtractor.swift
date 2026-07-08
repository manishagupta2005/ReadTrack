import Foundation
import UIKit
import Vision
import CoreGraphics

// MARK: - Text Extraction Errors
enum TextExtractionError: LocalizedError {
    case invalidImage
    case noTextDetected
    case extractionFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Could not process the image. Please try a different photo."
        case .noTextDetected:
            return "No text was detected in the image. Please retake the photo with the error message clearly visible."
        case .extractionFailed(let reason):
            return "Text extraction failed: \(reason)"
        }
    }
}

// MARK: - Text Extractor (Vision OCR)
/// Standalone actor for extracting text from images using Apple's Vision framework.
/// Optimised for reading code and error messages — disables language correction
/// to preserve symbols, operators, and syntax that autocorrect would mangle.
actor TextExtractor {

    /// Extracts all visible text from the given image, preserving line breaks.
    /// - Parameter image: The `UIImage` to scan (camera capture or photo library).
    /// - Returns: The recognised text as a single string with `\n` line breaks.
    /// - Throws: `TextExtractionError` if the image can't be processed or no text is found.
    func extractText(from image: UIImage) async throws -> String {
        // Normalise orientation and get CGImage on the main actor
        let imageData = await MainActor.run { () -> (CGImage, CGImagePropertyOrientation)? in
            let normalized = image.normalizedOrientation()
            guard let cgImage = normalized.cgImage else { return nil }
            let orientation = CGImagePropertyOrientation(normalized.imageOrientation)
            return (cgImage, orientation)
        }

        guard let (cgImage, orientation) = imageData else {
            throw TextExtractionError.invalidImage
        }

        let text = try await performOCR(on: cgImage, orientation: orientation)

        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw TextExtractionError.noTextDetected
        }

        return text
    }

    // MARK: - Private OCR

    private func performOCR(on cgImage: CGImage, orientation: CGImagePropertyOrientation) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: TextExtractionError.extractionFailed(error.localizedDescription))
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation],
                      !observations.isEmpty else {
                    continuation.resume(returning: "")
                    return
                }

                // Preserve line breaks — each observation is roughly one line of text
                let lines = observations
                    .compactMap { $0.topCandidates(1).first?.string }

                let fullText = lines.joined(separator: "\n")
                continuation.resume(returning: fullText)
            }

            // Accurate mode for best results on code/error screenshots
            request.recognitionLevel = .accurate
            // Disable language correction — code symbols like !=, ->, :: etc.
            // get mangled by autocorrect
            request.usesLanguageCorrection = false

            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: TextExtractionError.extractionFailed(error.localizedDescription))
            }
        }
    }
}
