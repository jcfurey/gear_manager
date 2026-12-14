//
//  BarcodeScannerView.swift
//  ShutterManager
//

import SwiftUI
import UIKit
import AVFoundation

/// Detection stops the camera and shows the number. Only "Look Up Product" starts a request.
struct BarcodeScannerView: View {
    @StateObject private var scannerService = BarcodeScannerService(mode: .product)
    @StateObject private var lookupService = UPCLookupService()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let onBarcodeScanned: (String) -> Void
    let onProductFound: ((ProductInfo) -> Void)?

    @State private var lookupRequest: ProductBarcode?
    @State private var foundProduct: ProductInfo?
    @State private var showingManualEntry = false
    @State private var manualUPC = ""
    @State private var animateScanLine = false

    /// Wait for a nested presentation to close before dismissing the scanner or restarting capture.
    private enum NextAction { case finish, scanAgain }
    @State private var afterSheet: NextAction?

    var body: some View {
        ZStack {
            if case let .product(barcode) = scannerService.result {
                scanResult(barcode)
            } else {
                viewfinder
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear {
            if scannerService.result == nil && !showingManualEntry && afterSheet == nil {
                scannerService.startScanning()
            }
        }
        .onDisappear {
            lookupRequest = nil
            scannerService.stopScanning()
        }
        .onChange(of: scannerService.result) { _, scan in
            if scan != nil { UIAccessibility.post(notification: .screenChanged, argument: nil) }
        }
        .task(id: lookupRequest) {
            guard let barcode = lookupRequest else { return }
            let product = await lookupService.lookupProduct(barcode: barcode)
            guard !Task.isCancelled, lookupRequest == barcode, scannerService.result == .product(barcode) else { return }
            lookupRequest = nil
            foundProduct = product
        }
        .sheet(item: $foundProduct, onDismiss: sheetClosed) { product in
            ProductInfoView(
                productInfo: product,
                onUseProduct: { productInfo in
                    if let onProductFound {
                        onProductFound(productInfo)
                    } else {
                        onBarcodeScanned(productInfo.barcode)
                    }
                    afterSheet = .finish
                },
                onManualEntry: {
                    onBarcodeScanned(product.barcode)
                    afterSheet = .finish
                },
                onScanAgain: { afterSheet = .scanAgain }
            )
        }
        .sheet(isPresented: $showingManualEntry, onDismiss: sheetClosed) {
            ManualUPCEntrySheet(
                upc: $manualUPC,
                onSubmit: { upc in
                    HapticFeedbackManager.shared.success()
                    onBarcodeScanned(upc)
                    afterSheet = .finish
                    showingManualEntry = false
                },
                onCancel: {
                    HapticFeedbackManager.shared.buttonTap()
                    showingManualEntry = false
                }
            )
        }
    }

    private func sheetClosed() {
        let action = afterSheet
        afterSheet = nil
        manualUPC = ""
        switch action {
        case .finish: dismiss()
        case .scanAgain: scanAgain()
        case nil: break
        }
    }

    private func scanAgain() {
        lookupService.resetError()
        scannerService.startScanning()
    }

    private func scanResult(_ barcode: ProductBarcode) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 52))
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text("Barcode Scanned")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                Text(barcode.digits)
                    .font(.title3.monospacedDigit())
                    .textSelection(.enabled)
                    .speechSpellsOutCharacters()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))

                if lookupRequest != nil {
                    ProgressView("Looking up product…")
                } else {
                    if let error = lookupService.lastError {
                        Text(error).foregroundStyle(.orange)
                    }
                    Button("Use This Code") {
                        HapticFeedbackManager.shared.success()
                        onBarcodeScanned(barcode.digits)
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.black)
                    .accessibilityHint("Adds the number to your draft without looking it up.")
                    .accessibilityIdentifier("useScannedCodeButton")
                    Text("Only “Look Up Product” sends this number to UPCitemdb for product details.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                    Button("Look Up Product") { lookupRequest = barcode }
                        .buttonStyle(.bordered)
                        .accessibilityHint("Sends this number to UPCitemdb.")
                        .accessibilityIdentifier("lookUpProductButton")
                    Button("Scan Again") { scanAgain() }
                }
                Button("Cancel", role: .cancel) {
                    lookupRequest = nil
                    dismiss()
                }
                .accessibilityIdentifier("cancelProductScanButton")
            }
            .font(.headline)
            .controlSize(.large)
            .multilineTextAlignment(.center)
            .padding(24)
            .frame(maxWidth: 420)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
    }

    private var viewfinder: some View {
        ZStack {
            CameraPreview(scannerService: scannerService, isSessionReady: scannerService.isSessionReady)
                .ignoresSafeArea()
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text("Scan Barcode")
                        .font(.title2.bold())
                    Text("Point the camera at a UPC or EAN product barcode.")
                        .font(.subheadline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.black.opacity(0.7))

                Spacer(minLength: 0)
                if let error = scannerService.scanError {
                    ScrollView {
                        Text(error)
                            .padding()
                            .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .defaultScrollAnchor(.center, for: .alignment)
                } else if scannerService.isSessionReady {
                    scanningFrame
                } else if scannerService.isScanning {
                    ProgressView("Starting Camera…")
                        .padding()
                        .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
                }
                Spacer(minLength: 0)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 24) { scannerButtons }.fixedSize(horizontal: true, vertical: false)
                    VStack(spacing: 8) { scannerButtons }
                }
                .font(.headline)
                .controlSize(.large)
                .buttonStyle(.bordered)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.black.opacity(0.7))
            }
            .foregroundStyle(.white)
            .tint(.white)
            .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var scannerButtons: some View {
        Button("Cancel") {
            HapticFeedbackManager.shared.buttonTap()
            dismiss()
        }
        .accessibilityIdentifier("cancelProductScanButton")
        Button("Enter Manually") {
            HapticFeedbackManager.shared.buttonTap()
            scannerService.stopScanning()
            afterSheet = .scanAgain
            showingManualEntry = true
        }
        .accessibilityIdentifier("enterBarcodeManuallyButton")
    }

    private var scanningFrame: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.green, lineWidth: 3)
                if !reduceMotion {
                    Rectangle()
                        .fill(.green.opacity(0.8))
                        .frame(height: 2)
                        .offset(y: (animateScanLine ? 1 : -1) * geometry.size.height / 2)
                        .onAppear { animateScanLine = true }
                        .onDisappear { animateScanLine = false }
                        .animation(.linear(duration: 2).repeatForever(autoreverses: true), value: animateScanLine)
                }
                VStack {
                    HStack {
                        CornerBracket(corner: .topLeading)
                        Spacer()
                        CornerBracket(corner: .topTrailing)
                    }
                    Spacer()
                    HStack {
                        CornerBracket(corner: .bottomLeading)
                        Spacer()
                        CornerBracket(corner: .bottomTrailing)
                    }
                }
            }
        }
        .frame(maxWidth: 250, maxHeight: 150)
        .accessibilityHidden(true)
    }
}

// MARK: - Camera Preview

/// Hosts the `AVCaptureVideoPreviewLayer` for the scanner's capture session.
///
/// The layer is the camera's shared one (`getPreviewLayer()`), attached when the view is made and
/// again on update in case the light meter took it; updates otherwise only show or hide it, and
/// layout only resizes it. `updateUIView` used to tear
/// the layer down and build a new one on EVERY published change of the scanner (scan state,
/// errors, the scanned code…) — a visible flicker plus a fresh layer and layout pass each time.
struct CameraPreview: UIViewRepresentable {
    let scannerService: BarcodeScannerService
    /// The session has live inputs and outputs; until then the view stays black.
    let isSessionReady: Bool

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.attach(scannerService.getPreviewLayer())
        view.setPreviewVisible(isSessionReady)
        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        // The layer is shared with the light meter, which may have taken it.
        uiView.attach(scannerService.getPreviewLayer())
        uiView.setPreviewVisible(isSessionReady)
    }
}

// MARK: - Manual UPC Entry Sheet

/// Fallback sheet for typing a barcode by hand when scanning isn't possible.
/// Accepts 8/12/13/14-digit codes (EAN-8, UPC-A, EAN-13, GTIN-14).
struct ManualUPCEntrySheet: View {
    @Binding var upc: String
    let onSubmit: (String) -> Void
    let onCancel: () -> Void
    
    var isValidUPC: Bool {
        let trimmed = upc.trimmingCharacters(in: .whitespaces)
        return ProductBarcode.isValidManualCode(trimmed)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("UPC/Barcode Number") {
                    TextField("Enter 8, 12, 13, or 14 digit code", text: $upc)
                        .accessibilityIdentifier("manualBarcodeField")
                        .keyboardType(.numberPad)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                    
                    if !upc.isEmpty && !isValidUPC {
                        Label(
                            "Invalid format - must be 8, 12, 13, or 14 digits",
                            systemImage: "exclamationmark.circle.fill"
                        )
                        .foregroundColor(.orange)
                        .font(.caption)
                    }
                }
                
                Section("Common UPC Formats") {
                    Text("Typing a code adds it to your draft without a lookup.")
                        .font(.subheadline)
                    Text("EAN-8: 8 digits")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("UPC-A: 12 digits")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("EAN-13: 13 digits")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("GTIN-14: 14 digits")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Enter Barcode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Use Code") {
                        let trimmed = upc.trimmingCharacters(in: .whitespaces)
                        onSubmit(trimmed)
                    }
                    .disabled(!isValidUPC)
                }
            }
        }
    }
}

// MARK: - Corner Bracket

/// Decorative L-shaped corner bracket for one corner of the scanner viewfinder.
struct CornerBracket: View {
    enum Corner {
        case topLeading, topTrailing, bottomLeading, bottomTrailing
    }
    
    let corner: Corner
    
    var body: some View {
        Path { path in
            let size: CGFloat = 20
            
            switch corner {
            case .topLeading:
                path.move(to: CGPoint(x: size, y: 0))
                path.addLine(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 0, y: size))
            case .topTrailing:
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: size, y: 0))
                path.addLine(to: CGPoint(x: size, y: size))
            case .bottomLeading:
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 0, y: size))
                path.addLine(to: CGPoint(x: size, y: size))
            case .bottomTrailing:
                path.move(to: CGPoint(x: size, y: 0))
                path.addLine(to: CGPoint(x: size, y: size))
                path.addLine(to: CGPoint(x: 0, y: size))
            }
        }
        .stroke(Color.white, lineWidth: 3)
        .frame(width: 20, height: 20)
    }
}

#Preview {
    BarcodeScannerView(
        onBarcodeScanned: { _ in },
        onProductFound: { _ in }
    )
}
