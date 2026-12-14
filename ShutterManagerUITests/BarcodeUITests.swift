//
//  BarcodeUITests.swift
//  ShutterManagerUITests
//
//  In-memory launches use a fixed retail scan and an offline product response.
//

import XCTest

final class BarcodeUITests: XCTestCase {
    private func openScanner(simulatedScan: Bool = true) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestInMemory"]
        if simulatedScan { app.launchArguments.append("-uiTestProductBarcode") }
        app.launch()
        selectTab("Inventory", in: app)
        let scan = app.buttons["scanProductBarcodeButton"].firstMatch
        tap(app.buttons["addGearButton"].firstMatch, toShow: scan)
        let action = simulatedScan ? "useScannedCodeButton" : "enterBarcodeManuallyButton"
        tap(scan, toShow: app.buttons[action].firstMatch)
        return app
    }

    @MainActor
    func testScanWaitsForAChoiceAndCanUseOnlyTheNumber() {
        let app = openScanner()
        let number = app.staticTexts["0036000291452"].firstMatch
        XCTAssertTrue(number.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["lookUpProductButton"].exists)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "UPCitemdb")).firstMatch.exists)
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Retail barcode choices"
        capture.lifetime = .keepAlways
        add(capture)
        XCTAssertFalse(app.navigationBars["Product Found"].exists)
        tapToClose(app.buttons["useScannedCodeButton"].firstMatch)
        XCTAssertTrue(app.navigationBars["New Gear"].waitForExistence(timeout: 5))
        // SwiftUI exposes the draft's LabeledContent as one label including the field name.
        XCTAssertTrue(app.staticTexts["UPC, 0036000291452"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["saveGearButton"].isEnabled, "The draft should have no make or model yet")
    }

    @MainActor
    func testOptionalLookupCanBeCancelledThenAppliedToTheDraft() {
        let app = openScanner()
        let lookup = app.buttons["lookUpProductButton"].firstMatch
        let result = app.navigationBars["Product Found"].firstMatch
        tap(lookup, toShow: result)
        XCTAssertTrue(app.staticTexts["NW-45"].exists)
        tap(result.buttons["Cancel"].firstMatch, toShow: lookup)
        tap(lookup, toShow: result)
        tap(app.buttons["Add to Inventory"].firstMatch, toShow: app.navigationBars["New Gear"])
        XCTAssertTrue(app.buttons["saveGearButton"].isEnabled)
        XCTAssertEqual(app.textFields["gearMakeField"].value as? String, "Northwind")
        XCTAssertEqual(app.textFields["gearModelField"].value as? String, "NW-45")
    }

    @MainActor
    func testManualEntryWorksWithoutACameraAndCancelDropsTheInput() {
        let app = openScanner(simulatedScan: false)
        let manual = app.buttons["enterBarcodeManuallyButton"].firstMatch
        let field = app.textFields["manualBarcodeField"].firstMatch
        let use = app.buttons["Use Code"].firstMatch
        tap(manual, toShow: field)
        replaceText(in: field, with: "1234")
        XCTAssertFalse(use.isEnabled)
        tap(app.navigationBars["Enter Barcode"].buttons["Cancel"].firstMatch, toShow: manual)
        tap(manual, toShow: field)
        XCTAssertFalse(use.isEnabled)
        XCTAssertNotEqual(field.value as? String, "1234")
        replaceText(in: field, with: "036000291452")
        XCTAssertTrue(use.isEnabled)
        tap(use, toShow: app.navigationBars["New Gear"])
        XCTAssertTrue(app.staticTexts["UPC, 036000291452"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["saveGearButton"].isEnabled)
    }
}
