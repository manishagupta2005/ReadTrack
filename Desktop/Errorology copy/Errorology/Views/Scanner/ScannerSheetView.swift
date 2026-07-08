import SwiftUI
import PhotosUI

// MARK: - Main Scanner Sheet
struct ScannerSheetView: View {
    @StateObject private var viewModel = ErrorScannerViewModel()
    @EnvironmentObject var userData: UserData
    @Environment(\.dismiss) var dismiss

    @Binding var selectedDetent: PresentationDetent
    @Binding var scannedErrorToOpen: ErrorItem?

    @State private var showCamera = false
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            // Clear background so liquid glass sheet shows through
            Color.clear.ignoresSafeArea()

            switch viewModel.scanState {
            case .idle:
                idleView
            case .previewing:
                previewView
            case .processing(let phase):
                processingView(phase: phase)
            case .result(let result):
                resultView(result: result)
            case .error(let message):
                errorView(message: message)
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            NativeCameraPicker { image in
                if let image = image {
                    viewModel.setImageForPreview(image)
                }
            }
            .ignoresSafeArea()
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem = newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    viewModel.setImageForPreview(image)
                }
            }
            selectedPhotoItem = nil
        }
        // Expand sheet when state changes
        .onChange(of: viewModel.scanState) { _, newState in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                switch newState {
                case .idle:
                    selectedDetent = .height(240)
                case .previewing, .processing(_), .result, .error:
                    selectedDetent = .medium
                }
            }
        }
    }

    // MARK: - Idle View
    private var idleView: some View {
        VStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("Scan Error")
                    .font(.title3.bold())
                    .foregroundColor(.primary)
                    .padding(.top, 16)

                Text("Identify your coding error instantly")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer().frame(height: 20)

            VStack(spacing: 10) {
                // Camera
                Button { showCamera = true } label: {
                    scanOptionRow(
                        icon: "camera.fill",
                        iconColor: .orange,
                        title: "Take Photo",
                        subtitle: "Capture error from screen"
                    )
                }
                .buttonStyle(.plain)

                // Gallery
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    scanOptionRow(
                        icon: "photo.on.rectangle.angled",
                        iconColor: .blue,
                        title: "Upload Photo",
                        subtitle: "Pick from photo library"
                    )
                }
            }
            .padding(.horizontal, 20)

            Spacer()
        }
    }

    private func scanOptionRow(icon: String, iconColor: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.ultraThinMaterial)
        )
    }

    // MARK: - Preview View (medium sheet — photo shown big)
    private var previewView: some View {
        VStack(spacing: 0) {
            // Big photo
            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.orange.opacity(0.35), lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                    .padding(.horizontal, 20)
                    .frame(maxHeight: .infinity)
            }

            // Action buttons
            VStack(spacing: 10) {
                Button {
                    viewModel.startAnalysis()
                } label: {
                    Text("Analyze Error")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Processing View
    private func processingView(phase: AnalysisPhase) -> some View {
        VStack(spacing: 24) {
            Spacer()

            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
                    .padding(.horizontal, 40)
            }

            ShimmerAnalyzingView(phase: phase)

            Spacer()
        }
    }

    // MARK: - Result View
    private func resultView(result: ErrorAnalysisResult) -> some View {
        if result.errorName == "Unrecognized Error" {
            return AnyView(unrecognizedView)
        }

        return AnyView(
            ScrollView {
                VStack(spacing: 20) {
                    // Scanned image thumbnail
                    if let image = viewModel.selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 140)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.orange.opacity(0.2), lineWidth: 1)
                            )
                            .padding(.horizontal, 40)
                            .padding(.top, 16)
                    }

                    // Animated success badge
                    ResultBadge(isSuccess: true)

                    // Error name + category + language pills
                    VStack(spacing: 6) {
                        Text(result.errorName)
                            .font(.title2.bold())
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 8) {
                            Text(result.category)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.orange)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(Color.orange.opacity(0.12))
                                .clipShape(Capsule())

                            if result.language != "Unknown" {
                                Text(result.language)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .background(Color.blue.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    // AI Explanation card
                    if !result.aiExplanation.isEmpty {
                        TextCard(title: "AI Analysis") {
                            Text(result.aiExplanation)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    // Why This Happens card
                    TextCard(title: "Why This Happens") {
                        Text(result.reason)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // How to Fix It card
                    TextCard(title: "How to Fix It") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(result.solution.components(separatedBy: "\n"), id: \.self) { step in
                                if !step.isEmpty {
                                    Text(step)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineSpacing(3)
                                }
                            }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }

                    // Learn More → ErrorDetailView (dismisses sheet then opens)
                    if let matched = result.matchedErrorItem {
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                scannedErrorToOpen = matched
                            }
                        } label: {
                            Text("Learn More")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color.orange)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
        )
    }

    // MARK: - Unrecognized Error View
    private var unrecognizedView: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "xmark.circle")
                .font(.system(size: 56, weight: .light))
                .foregroundColor(.red.opacity(0.7))

            Text("Couldn't Identify the Error")
                .font(.title3.bold())
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)

            Text("We couldn't recognize the error in this image. Please try with a clearer photo.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()

            Button {
                viewModel.reset()
            } label: {
                Text("Try Again")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Generic Error View
    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(.orange)

            VStack(spacing: 6) {
                Text("Something Went Wrong")
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            Button {
                viewModel.reset()
            } label: {
                Text("Try Again")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Result Badge (Animated)
private struct ResultBadge: View {
    let isSuccess: Bool
    @State private var animate = false
    @State private var pulse   = false

    var body: some View {
        ZStack {
            Circle()
                .fill(badgeColor.opacity(0.1))
                .frame(width: 100, height: 100)
                .scaleEffect(pulse ? 1.15 : 0.85)
                .opacity(pulse ? 0.4 : 0)

            Circle()
                .fill(badgeColor.opacity(0.08))
                .frame(width: 80, height: 80)

            Image(systemName: isSuccess ? "checkmark.circle.fill" : "questionmark.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(badgeColor)
                .scaleEffect(animate ? 1.0 : 0.3)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { animate = true }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { pulse = true }
        }
    }

    private var badgeColor: Color { isSuccess ? .green : .orange }
}

// MARK: - Text Card
private struct TextCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.primary)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Shimmer Analyzing View
private struct ShimmerAnalyzingView: View {
    let phase: AnalysisPhase
    @State private var shimmerOffset: CGFloat = -200
    @State private var rotation: Double = 0

    private var phaseText: String {
        switch phase {
        case .extractingText: return "Reading your photo..."
        case .classifyingError: return "Identifying the error..."
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.2), lineWidth: 3)
                    .frame(width: 56, height: 56)

                Circle()
                    .trim(from: 0, to: 0.3)
                    .stroke(
                        LinearGradient(
                            colors: [.orange, .orange.opacity(0.1)],
                            startPoint: .leading, endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(rotation))

                Image(systemName: "text.viewfinder")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.orange)
            }

            Text(phaseText)
                .font(.headline)
                .foregroundColor(.primary)

            VStack(alignment: .leading, spacing: 10) {
                shimmerLine(width: 200)
                shimmerLine(width: 160)
                shimmerLine(width: 180)
            }
            .padding(.horizontal, 40)
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                rotation = 360
            }
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                shimmerOffset = 200
            }
        }
    }

    private func shimmerLine(width: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(UIColor.secondarySystemGroupedBackground))
            .frame(width: width, height: 12)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.white.opacity(0.15), .clear],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .offset(x: shimmerOffset)
            )
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Native Camera Picker
/// Wraps `UIImagePickerController` and uses `AppDelegate.orientationLock`
/// to force the entire modal into portrait — no black corners, no edge
/// movement, exactly like the native iOS Camera app.
struct NativeCameraPicker: UIViewControllerRepresentable {

    /// Delivered on the main thread after the user takes or cancels a photo.
    let onImagePicked: (UIImage?) -> Void

    @Environment(\.dismiss) private var dismiss

    // MARK: Coordinator
    final class Coordinator: NSObject,
        UIImagePickerControllerDelegate,
        UINavigationControllerDelegate {

        private let parent: NativeCameraPicker

        init(_ parent: NativeCameraPicker) {
            self.parent = parent
        }

        /// User confirmed a photo — normalise EXIF orientation, then hand off.
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let image = (info[.originalImage] as? UIImage)?.normalizedOrientation()
            parent.onImagePicked(image)
            unlockOrientation()
            parent.dismiss()
        }

        /// User tapped Cancel.
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.onImagePicked(nil)
            unlockOrientation()
            parent.dismiss()
        }

        /// Restore normal orientation after camera is dismissed.
        private func unlockOrientation() {
            AppDelegate.orientationLock = .portrait
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        // Lock orientation to portrait BEFORE presenting the camera
        AppDelegate.orientationLock = .portrait

        // Force the device to portrait if it's currently in landscape
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let geometryPreferences = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .portrait)
            windowScene.requestGeometryUpdate(geometryPreferences) { error in
                print("⚠️ Orientation update error: \(error.localizedDescription)")
            }
        }
        // Also tell UIKit to re-evaluate supported orientations
        UIViewController.attemptRotationToDeviceOrientation()

        let picker                 = UIImagePickerController()
        picker.sourceType          = .camera
        picker.cameraCaptureMode   = .photo
        picker.cameraDevice        = .rear
        picker.allowsEditing       = false
        picker.showsCameraControls = true
        picker.delegate            = context.coordinator

        return picker
    }

    /// Nothing to update — UIImagePickerController owns its own state.
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    static func dismantleUIViewController(_ uiViewController: UIImagePickerController, coordinator: Coordinator) {
        // Safety: ensure orientation is restored if the view is torn down
        AppDelegate.orientationLock = .portrait
    }
}

