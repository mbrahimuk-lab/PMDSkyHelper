import SwiftUI
import AVFoundation
import Vision

struct CameraOCRView: View {
    let expectedLength: Int
    let onScanned: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var capturedCleanCode: String = ""
    @State private var checksumLocked: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                OCRScannerRepresentable(expectedLength: expectedLength) { sanitized in
                    guard !checksumLocked else { return }
                    capturedCleanCode = sanitized

                    // Live Checksum Auto-Lock when 54-char SOS Mail passes CRC-32
                    if expectedLength == 54 && PMDCrypto.isValidSOSChecksum(sanitized) {
                        checksumLocked = true
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            onScanned(PMDCrypto.toDisplaySymbols(sanitized))
                            dismiss()
                        }
                    }
                }
                .ignoresSafeArea()

                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(checksumLocked ? Color.green : (capturedCleanCode.count == expectedLength ? Color.cyan : Color.yellow), lineWidth: 3.5)
                        .frame(height: 155)
                        .padding(.horizontal, 24)
                        .background(Color.black.opacity(0.15))

                    Spacer()

                    VStack(spacing: 12) {
                        HStack {
                            Text(checksumLocked ? "CRC-32 Checksum Verified! Auto-locking..." : "Detected (\(capturedCleanCode.count)/\(expectedLength) chars)")
                                .font(.caption.bold())
                                .foregroundColor(checksumLocked ? .green : .secondary)
                        }

                        Text(capturedCleanCode.isEmpty
                             ? "Align the 3DS password box inside the frame"
                             : PMDCrypto.formatGroups(PMDCrypto.toDisplaySymbols(capturedCleanCode), groupSize: expectedLength == 54 ? 6 : 5, perLine: 3))
                            .font(.system(.body, design: .monospaced).bold())
                            .multilineTextAlignment(.center)
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(8)

                        HStack(spacing: 12) {
                            Button("Cancel") { dismiss() }
                                .buttonStyle(.bordered)

                            Button("Use Code Now") {
                                onScanned(PMDCrypto.toDisplaySymbols(capturedCleanCode))
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(capturedCleanCode.isEmpty)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
                    .padding()
                }
            }
            .navigationTitle("Scan 3DS Screen")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct OCRScannerRepresentable: UIViewControllerRepresentable {
    let expectedLength: Int
    let onDetect: (String) -> Void

    func makeUIViewController(context: Context) -> ScannerViewController {
        let vc = ScannerViewController()
        vc.expectedLength = expectedLength
        vc.onDetect = onDetect
        return vc
    }

    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {}
}

class ScannerViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate {
    var expectedLength: Int = 54
    var onDetect: ((String) -> Void)?

    private let captureSession = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var lastProcessTime = Date.distantPast

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    private func setupCamera() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }

        if captureSession.canAddInput(input) { captureSession.addInput(input) }

        let output = AVCaptureVideoDataOutput()
        output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "ocr.camera.queue"))
        if captureSession.canAddOutput(output) { captureSession.addOutput(output) }

        let preview = AVCaptureVideoPreviewLayer(session: captureSession)
        preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(preview)
        self.previewLayer = preview

        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        let now = Date()
        guard now.timeIntervalSince(lastProcessTime) > 0.3,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lastProcessTime = now

        let request = VNRecognizeTextRequest { [weak self] req, _ in
            guard let self = self,
                  let observations = req.results as? [VNRecognizedTextObservation] else { return }
            let raw = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
            let clean = PMDCrypto.sanitizeScannedPassword(raw, expectedLength: self.expectedLength)
            DispatchQueue.main.async {
                self.onDetect?(clean)
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
        try? handler.perform([request])
    }
}
