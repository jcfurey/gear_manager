//
//  AppConfigurationTests.swift
//  ShutterManagerTests
//
//  Checks the identifiers the App Store, CloudKit and backups depend on.
//

import Foundation
import Testing
@testable import ShutterManager

struct AppConfigurationTests {
    /// Unit tests are hosted in the app, so `Bundle.main` is the app bundle.
    @Test func bundleIdentifierIsStable() {
        #expect(Bundle.main.bundleIdentifier == "jcameronfurey.shuttermanager")
    }

    @Test func displayNameIsShutterManager() {
        let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
        #expect(name == "Shutter Manager")
    }

    @Test func appIncludesPrivacyReasonsForPreferencesAndFileMetadata() throws {
        let url = try #require(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        let manifest = try #require(plist as? [String: Any])
        #expect(manifest["NSPrivacyTracking"] as? Bool == false)
        let entries = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func reasons(_ category: String) -> Set<String> {
            let entry = entries.first { $0["NSPrivacyAccessedAPIType"] as? String == category }
            return Set(entry?["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [])
        }
        #expect(reasons("NSPrivacyAccessedAPICategoryUserDefaults") == ["CA92.1"])
        #expect(reasons("NSPrivacyAccessedAPICategoryFileTimestamp") == ["C617.1", "3B52.1"])
    }
}
