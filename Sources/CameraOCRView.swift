import SwiftUI
import AVFoundation
import Vision

struct CameraOCRView: View {
    let expectedLength: Int
    let onScanned: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var liveText: String = "Point camera at the password on your 3DS screen..."
    @State private var capturedCleanCode: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                OCRScannerRepresentable(expectedLength: expectedLength) { rawText, sanitized in
                    liveText = rawText
                    capturedCleanCode = sanitized
                }
                .ignoresSafeArea()

                VStack {
                    Spacer()
                    // Target reticle box
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(capturedCleanCode.count == expectedLength ? Color.green : Color.yellow, lineWidth: 3)
                        .frame(height: 150)
                        .padding(.horizontal, 24)
                        .background(Color.black.opacity(0.15))

                    Spacer()

                    VStack(spacing: 12) {
                        Text("Detected (\(capturedCleanCode.count)/\(expectedLength) chars)")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)

                        Text(capturedCleanCode.isEmpty ? "Align the password grid inside the box" : PMDCrypto.formatGroups(capturedCleanCode, groupSize: expectedLength == 54 ? 6 : 5, perLine: 3))
                            .font(.system(.body, design: .monospaced).bold())
                            .multilineTextAlignment(.center)
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(8)

                        HStack(spacing: 12) {
                            Button("Cancel") {
                                dismiss()
                            }
                            .buttonStyle(.bordered)

                            Button("Use Code") {
                                onScanned(capturedCleanCode)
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
    let onDetect: (String, String) -> Void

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
    var onDetect: ((String, String) -> Void)?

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

        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
        }

        let output = AVCaptureVideoDataOutput()
        output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "ocr.camera.queue"))
        if captureSession.canAddOutput(output) {
            captureSession.addOutput(output)
        }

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
        guard now.timeIntervalSince(lastProcessTime) > 0.35,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lastProcessTime = now

        let request = VNRecognizeTextRequest { [weak self] req, _ in
            guard let self = self,
                  let observations = req.results as? [VNRecognizedTextObservation] else { return }
            let raw = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
            let clean = PMDCrypto.sanitizeScannedPassword(raw, expectedLength: self.expectedLength)
            DispatchQueue.main.async {
                self.onDetect?(raw, clean)
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
        try? handler.perform([request])
    }
}
