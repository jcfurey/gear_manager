//
//  SavedPlaceTests.swift
//  ShutterManagerTests
//
//  Saved places: the planner's stored selection, and that export, import and backups carry them.
//

import Foundation
import SwiftData
import Testing
@testable import ShutterManager

@MainActor
struct SavedPlaceTests {
    private func export(places: [SavedPlace]) throws -> Data {
        let service = DataExportService(settingsStore: TestSupport.makeDefaults())
        let document = service.buildExportData(configuration: .init(format: .json),
                                               library: LibraryContents(gearItems: [], developmentRecipes: [],
                                                                        savedPlaces: places))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(document)
    }

    private func samplePlace() -> SavedPlace {
        SavedPlace(name: "Mesa Arch", coordinate: GeoCoordinate(latitude: 38.3895, longitude: -109.8679),
                   timeZoneIdentifier: "America/Denver", notes: "Sunrise through the arch")
    }

    @Test func placeFormatsCoordinatesAndUsesItsOwnTimeZone() {
        let value = PlaceValue(name: "Home", coordinate: GeoCoordinate(latitude: -33.9, longitude: 151.2),
                               timeZoneIdentifier: "Australia/Sydney", savedPlaceID: UUID())
        #expect(value.timeZone.identifier == "Australia/Sydney")
        #expect(value.coordinateText == "33.9000° S, 151.2000° E")
        #expect(PlaceValue(name: "x", coordinate: GeoCoordinate(latitude: 0, longitude: 0)).timeZone == .current)
    }

    @Test(arguments: ["Current Location", "Pin on map"])
    func unsavedSelectionsStayInMemoryOnly(name: String) {
        let suite = "tests.\(UUID())"
        let defaults = TestSupport.makeDefaults(suite)
        let saved = samplePlace()
        let picked = PlaceValue(name: name, coordinate: GeoCoordinate(latitude: 40, longitude: -81))
        var planner = PlannerPlaceSelection(defaults: defaults)
        planner.select(saved.value)
        planner.select(picked)
        #expect(planner.place(in: [saved]) == picked)
        #expect(defaults.persistentDomain(forName: suite)?.isEmpty != false)
        #expect(PlannerPlaceSelection(defaults: defaults).place(in: [saved]) == nil)
        planner.select(nil)
        #expect(planner.place(in: [saved]) == nil)
    }

    @Test func savedSelectionsResolveByIDAgainstTheCurrentLibrary() {
        let defaults = TestSupport.makeDefaults()
        let place = samplePlace()
        var planner = PlannerPlaceSelection(defaults: defaults)
        planner.select(place.value)
        #expect(defaults.string(forKey: Constants.UserDefaultsKeys.plannerPlaceID) == place.id.uuidString)
        let reopened = PlannerPlaceSelection(defaults: defaults)
        place.name = "Updated name"
        #expect(reopened.place(in: [place]) == place.value)
        #expect(reopened.place(in: []) == nil)
        place.latitude = 120
        #expect(reopened.place(in: [place]) == nil)
    }

    @Test func migrationDiscardsOldCoordinatesAndKeepsOnlyAnExplicitlySavedID() {
        let defaults = TestSupport.makeDefaults()
        let legacyKey = "tools.values.sky.place"
        let place = samplePlace()
        let current = """
        {"name":"Current Location","coordinate":{"latitude":40,"longitude":-81},"timeZoneIdentifier":""}
        """
        for oldValue in [current, "damaged JSON"] {
            defaults.set(oldValue, forKey: legacyKey)
            PlannerPlaceSelection.migrateLegacyPlace(in: defaults)
            #expect(defaults.object(forKey: legacyKey) == nil)
            #expect(defaults.object(forKey: Constants.UserDefaultsKeys.plannerPlaceID) == nil)
        }
        let saved = """
        {"name":"Old name","coordinate":{"latitude":40,"longitude":-81},"savedPlaceID":"\(place.id.uuidString)"}
        """
        defaults.set(saved, forKey: legacyKey)
        PlannerPlaceSelection.migrateLegacyPlace(in: defaults)
        PlannerPlaceSelection.migrateLegacyPlace(in: defaults)
        #expect(defaults.object(forKey: legacyKey) == nil)
        #expect(PlannerPlaceSelection(defaults: defaults).place(in: [place]) == place.value)
    }

    @Test func placesRoundTripThroughJSON() async throws {
        let source = try TestSupport.makeContainer()
        let place = samplePlace()
        source.mainContext.insert(place)
        try source.mainContext.save()
        let data = try export(places: [place])

        let destination = try TestSupport.makeContainer()
        let service = DataImportService(settingsStore: TestSupport.makeDefaults())
        try await service.importData(from: data, to: destination.mainContext, strategy: .merge)
        try await service.importData(from: data, to: destination.mainContext, strategy: .merge)
        let restored = try destination.mainContext.fetch(FetchDescriptor<SavedPlace>())
        #expect(restored.count == 1, "Merging twice keeps one copy")
        let first = try #require(restored.first)
        #expect(first.id == place.id)
        #expect(first.name == "Mesa Arch")
        #expect(first.latitude == 38.3895)
        #expect(first.longitude == -109.8679)
        #expect(first.timeZoneIdentifier == "America/Denver")
        #expect(first.notes == "Sunrise through the arch")
        #expect(first.value.savedPlaceID == place.id)

        try await service.importData(from: try export(places: []), to: destination.mainContext, strategy: .replace)
        #expect(try destination.mainContext.fetch(FetchDescriptor<SavedPlace>()).isEmpty)
    }

    @Test func unusableCoordinatesAreDroppedNotImported() async throws {
        let container = try TestSupport.makeContainer()
        let broken = samplePlace()
        broken.latitude = .nan
        let service = DataExportService(settingsStore: TestSupport.makeDefaults())
        let document = service.buildExportData(configuration: .init(format: .json),
                                               library: LibraryContents(gearItems: [], developmentRecipes: [],
                                                                        savedPlaces: [broken, samplePlace()]))
        #expect(service.lastReplacedValueCount == 1)
        #expect(document.places.first?.latitude == nil)
        try ImportDocument.validate(document)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try await DataImportService(settingsStore: TestSupport.makeDefaults()).importData(
            from: try encoder.encode(document), to: container.mainContext, strategy: .replace)
        #expect(try container.mainContext.fetch(FetchDescriptor<SavedPlace>()).count == 1)
    }

    @Test func libraryContentsAndDeleteCoverPlaces() throws {
        let container = try TestSupport.makeContainer()
        let context = container.mainContext
        context.insert(samplePlace())
        try context.save()
        let library = try LibraryContents.fetch(from: context)
        #expect(library.savedPlaces.count == 1)
        #expect(library.otherRecordCount == 1)
        #expect(!library.isEmpty)
        try context.deleteEveryRecord()
        try context.save()
        #expect(try context.fetch(FetchDescriptor<SavedPlace>()).isEmpty)
    }
}
