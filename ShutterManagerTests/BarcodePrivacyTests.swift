//
//  BarcodePrivacyTests.swift
//  ShutterManagerTests
//

import AVFoundation
import Foundation
import Testing
@testable import ShutterManager

@MainActor
struct BarcodePrivacyTests {
    @Test func retailAndLabelOutputsAreDisjoint() throws {
        let products = BarcodeScanMode.product
        let labels = BarcodeScanMode.label
        #expect(products.types == [.ean8, .ean13, .upce])
        #expect(labels.types == [.qr])
        let number = "0036000291452"
        let localLink = "shuttermanager://gear/87B853AA-FE18-4973-94EC-D1A06F07529A"
        for type: AVMetadataObject.ObjectType in [.qr, .pdf417, .code128, .code39, .code93, .dataMatrix, .aztec] {
            #expect(products.decode(number, type: type) == nil)
            #expect(products.decode(localLink, type: type) == nil)
        }
        for type in products.types {
            #expect(labels.decode(number, type: type) == nil)
        }
        #expect(labels.decode(localLink, type: .qr) == .label(localLink))
        #expect(LabelLink(text: localLink) != nil)
        #expect(labels.decode(number, type: .qr) == .label(number))
        #expect(LabelLink(text: number) == nil)
        #expect(labels.decode("", type: .qr) == nil)
    }

    @Test func retailScansRequireTheCorrectNumberOfASCIIDigits() throws {
        let cases: [(String, AVMetadataObject.ObjectType)] = [
            ("0036000291452", .ean13), ("4006381333931", .ean13), ("96385074", .ean8), ("04252614", .upce)
        ]
        for (value, type) in cases {
            let scan = try #require(ProductBarcode(value, type: type))
            #expect(scan.digits == value)
            #expect(BarcodeScanMode.product.decode(value, type: type) == .product(scan))
            #expect(ProductBarcode(value + "1", type: type) == nil)
            #expect(ProductBarcode(String(value.dropFirst()), type: type) == nil)
        }
        for value in ["", "1234567 ", "1234567\n", "１２３４５６７８", "١٢٣٤٥٦٧٨", "1234&x=1",
                      "036000291452", "12345678901234", "https://x.com", "123456789012X"] {
            for type in ProductBarcode.types {
                #expect(ProductBarcode(value, type: type) == nil)
            }
        }
    }

    @Test func manualNumbersRemainLocalAndSupportAllFourLengths() {
        for length in 0...16 {
            let valid = [8, 12, 13, 14].contains(length)
            #expect(ProductBarcode.isValidManualCode(String(repeating: "0", count: length)) == valid)
        }
        for text in ["１２３４５６７８", "١٢٣٤٥٦٧٨", "1234567X", "123 4567", "12345678&x=1"] {
            #expect(!ProductBarcode.isValidManualCode(text))
        }
    }

    @Test func lookupSendsOnlyTheNumberAndCachesTheResult() async throws {
        let scan = try #require(ProductBarcode("0036000291452", type: .ean13))
        var requests: [URLRequest] = []
        let service = UPCLookupService { request in
            requests.append(request)
            let json = #"{"code":"OK","items":[{"title":"NW-45","images":["file:///invalid","http://example.org/a","https://name@example.org/a","https://example.org/b"]}]}"#
            return try Self.response(request, body: json)
        }
        let first = await service.lookupProduct(barcode: scan)
        let second = await service.lookupProduct(barcode: scan)
        #expect(first?.barcode == scan.digits)
        #expect(first?.imageURL?.absoluteString == "https://example.org/b")
        #expect(second?.name == "NW-45")
        #expect(requests.count == 1)
        let request = try #require(requests.first)
        #expect(request.url?.absoluteString == "https://api.upcitemdb.com/prod/trial/lookup?upc=0036000291452")
        #expect(request.httpMethod == "GET")
        #expect(request.httpBody == nil)
        #expect(service.lastError == nil)
    }

    @Test func lookupFailureCanBeRetriedAndMissIsRemembered() async throws {
        let scan = try #require(ProductBarcode("96385074", type: .ean8))
        var attempts = 0
        let service = UPCLookupService { request in
            attempts += 1
            if attempts == 1 { throw URLError(.notConnectedToInternet) }
            return try Self.response(request, body: #"{"code":"OK","items":[]}"#)
        }
        _ = await service.lookupProduct(barcode: scan)
        #expect(service.lastError?.contains("Network") == true)
        service.resetError()
        #expect(service.lastError == nil)
        _ = await service.lookupProduct(barcode: scan)
        #expect(service.lastError?.contains("not found") == true)
        _ = await service.lookupProduct(barcode: scan)
        #expect(attempts == 2)
    }

    @Test func cancelledLookupDiscardsLateResults() async throws {
        let scan = try #require(ProductBarcode("96385074", type: .ean8))
        var attempts = 0
        let service = UPCLookupService { request in
            attempts += 1
            if attempts == 1 { withUnsafeCurrentTask { $0?.cancel() } }
            return try Self.response(request, body: #"{"code":"OK","items":[{"title":"Northwind"}]}"#)
        }
        let task = Task { await service.lookupProduct(barcode: scan) }
        let cancelled = await task.value
        #expect(cancelled == nil)
        #expect(service.lastError == nil)
        let retry = await service.lookupProduct(barcode: scan)
        #expect(retry?.name == "Northwind")
        #expect(attempts == 2)
    }

    private static func response(_ request: URLRequest, body: String) throws -> (Data, URLResponse) {
        let url = try #require(request.url)
        let response = try #require(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
        return (Data(body.utf8), response)
    }
}
