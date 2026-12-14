@preconcurrency import SwiftUI
@preconcurrency import AVFoundation

/// Only camera results from a retail symbology can enter a product lookup.
/// A numeric QR label, serial number or manually entered string is never a lookup key.
struct ProductBarcode: Equatable, Sendable {
    let digits: String

    static let types: [AVMetadataObject.ObjectType] = [.ean8, .ean13, .upce]

    init?(_ value: String, type: AVMetadataObject.ObjectType) {
        // AVFoundation delivers UPC-A as EAN-13 with a leading zero. Keep that zero.
        guard Self.types.contains(type),
              value.utf8.count == (type == .ean13 ? 13 : 8),
              Self.isASCIINumber(value) else { return nil }
        digits = value
    }

    static func isValidManualCode(_ value: String) -> Bool {
        [8, 12, 13, 14].contains(value.utf8.count) && isASCIINumber(value)
    }

    private static func isASCIINumber(_ value: String) -> Bool {
        value.utf8.allSatisfy { (48...57).contains($0) }
    }
}

enum BarcodeScan: Equatable, Sendable {
    case product(ProductBarcode)
    case label(String)
}

enum BarcodeScanMode: Sendable {
    case product, label

    var types: [AVMetadataObject.ObjectType] {
        switch self {
        case .product: ProductBarcode.types
        case .label: [.qr]
        }
    }

    func decode(_ value: String, type: AVMetadataObject.ObjectType) -> BarcodeScan? {
        switch self {
        case .product:
            return ProductBarcode(value, type: type).map(BarcodeScan.product)
        case .label:
            return type == .qr && !value.isEmpty ? .label(value) : nil
        }
    }
}

@MainActor
class BarcodeScannerService: NSObject, ObservableObject {
    @Published var isScanning = false
    @Published private(set) var result: BarcodeScan?
    @Published var scanError: String?
    @Published var hasPermission = false
    @Published var isSessionReady = false

    private let mode: BarcodeScanMode
    private let capture: CaptureSessionCoordinator
    private let permissionProvider: (() async -> Bool)?
    private var startTask: Task<Void, Never>?
    private var generation = 0
    private var activeOutput: AVCaptureMetadataOutput?
    private var observers: [NSObjectProtocol] = []

    var session: AVCaptureSession? { capture.session }

    init(mode: BarcodeScanMode, capture: CaptureSessionCoordinator = .shared,
         permissionProvider: (() async -> Bool)? = nil) {
        self.mode = mode
        self.capture = capture
        self.permissionProvider = permissionProvider
        super.init()
        for name in [AVCaptureSession.runtimeErrorNotification, AVCaptureSession.wasInterruptedNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: self.capture.session, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.isScanning else { return }
                    self.stopScanning()
                    self.scanError = "Camera access was interrupted. Close the scanner and try again."
                }
            })
        }
    }

    func checkCameraPermissions() async {
        if let permissionProvider {
            hasPermission = await permissionProvider()
        } else {
            switch await CaptureSessionCoordinator.requestAccess() {
            case .granted: hasPermission = true
            case .denied: hasPermission = false
            case .noCamera:
                hasPermission = false
                scanError = "Camera not available on this device."
                return
            }
        }
        if !hasPermission {
            scanError = "Camera access is required. Enable it in Settings → Privacy & Security → Camera."
        }
    }

    func startScanning() {
        guard !isScanning else { return }
        generation &+= 1
        let requestedGeneration = generation
        isScanning = true
        isSessionReady = false
        result = nil
        scanError = nil
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if mode == .product, arguments.contains("-uiTestInMemory"), arguments.contains("-uiTestProductBarcode") {
            result = mode.decode("0036000291452", type: .ean13)
            isScanning = false
            return
        }
        #endif
        startTask = Task { [weak self] in
            guard let self else { return }
            defer { if generation == requestedGeneration { startTask = nil } }
            guard !Task.isCancelled else { return }
            await checkCameraPermissions()
            guard !Task.isCancelled, generation == requestedGeneration, isScanning else { return }
            guard hasPermission else { isScanning = false; return }
            do {
                let output = try await capture.startBarcodeScanning(delegate: self, types: mode.types)
                guard !Task.isCancelled, generation == requestedGeneration, isScanning else {
                    // `stopScanning()` ran while this start was in flight. The start hops off the
                    // main actor before enqueuing on the camera queue, so that stop's
                    // `capture.stop(for:)` can land on the queue FIRST — the session then starts
                    // after it and stayed running (camera indicator on) behind a stopped UI. Stop
                    // it again now, unless a newer scan has begun (its start reconfigures the session).
                    if !isScanning { capture.stop(for: .barcodeScanner) }
                    return
                }
                activeOutput = output
                isSessionReady = true
            } catch {
                guard generation == requestedGeneration else { return }
                isScanning = false
                isSessionReady = false
                activeOutput = nil
                scanError = error.localizedDescription
            }
        }
    }

    func stopScanning() {
        generation &+= 1
        startTask?.cancel()
        startTask = nil
        capture.stop(for: .barcodeScanner)
        isScanning = false
        isSessionReady = false
        activeOutput = nil
    }

    func getPreviewLayer() -> AVCaptureVideoPreviewLayer? {
        capture.previewLayer
    }

    deinit {
        startTask?.cancel()
        capture.stop(for: .barcodeScanner)
        for observer in observers { NotificationCenter.default.removeObserver(observer) }
    }
}

extension BarcodeScannerService: AVCaptureMetadataOutputObjectsDelegate {
    nonisolated func metadataOutput(_ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        // The delegate is registered on main. Reject callbacks from a stopped/replaced output.
        MainActor.assumeIsolated {
            guard isScanning, isSessionReady, output === activeOutput, result == nil else { return }
            for case let code as AVMetadataMachineReadableCodeObject in metadataObjects {
                guard let value = code.stringValue, let scan = mode.decode(value, type: code.type) else { continue }
                result = scan
                stopScanning()
                HapticFeedbackManager.shared.barcodeScanSuccess()
                return
            }
        }
    }
}
