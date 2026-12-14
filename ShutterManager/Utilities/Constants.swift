//
//  Constants.swift
//  ShutterManager
//
//  Single source of truth for app-wide magic numbers and configuration: app metadata, data
//  limits, backup and notification keys, maintenance presets, photo storage, UserDefaults keys,
//  and base UI values. Organized as nested enum namespaces (Constants.App.*, Constants.Photos.*).
//

import Foundation

/// App-wide constants, grouped by functional area into nested enum namespaces.
enum Constants {
    enum DataLimits {
        // Generous bounds for imported libraries; reject pathological files before allocating DTOs.
        /// The largest JSON file read or written: a JSON export, or the records inside a package.
        static let maximumImportBytes = 256 * 1024 * 1024
        /// The largest library package (the zip a library travels in, photos and all): 3 GB. The
        /// format's plain form holds a little under 4 GB.
        static let maximumPackageBytes = 3 * 1024 * 1024 * 1024
        /// A package's photos are written and read this many at a time, each lot in a context of
        /// its own that's let go, so memory stays small however large the library.
        static let packagePhotoBatch = 8
        static let maximumPhotoBytes = 25 * 1024 * 1024
        static let maximumRecords = 100_000
        /// Bound for physical measurements (focal length, aperture, filter thread, distance…).
        static let maximumMeasurement = 1_000_000.0
        /// Bound for counts that legitimately run high: shutter actuations, charge cycles.
        static let maximumCount = 1_000_000_000.0
        static let maximumMoney = 1_000_000_000_000.0
    }

    enum Backups {
        static let enabledKey = "backup.isEnabled"
        static let frequencyKey = "backup.frequency"
        static let retentionKey = "backup.maxBackups"
        static let photosKey = "backup.includePhotos"
        static let photoChoiceKey = "backup.photoChoiceConfirmed"
        static let retentionRange = 1...30
    }

    enum Notifications {
        /// The revision last scheduled for each gear reminder (sensor cleaning, loans due back),
        /// so a delivered reminder isn't reissued on every foreground.
        static let gearReminderRevisionsKey = "notifications.gearReminderRevisions"
    }

    // MARK: - App Information

    enum App {
        static let name = "Shutter Manager"

        /// Current app version from bundle info; falls back to "1.0.0".
        static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"

        static let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

        /// Where support questions go; the privacy policy names the same address.
        static let supportEmail = PrivacyPolicy.contactEmail

        /// `os.Logger` subsystem for every log line the app writes.
        static let loggerSubsystem = "jcameronfurey.shuttermanager"
    }

    // MARK: - Maintenance

    enum Maintenance {
        /// One selectable reminder cadence. `days == 0` means "not tracked".
        struct IntervalOption: Identifiable, Hashable {
            let label: String
            let days: Int
            var id: Int { days }
        }

        /// Sensor-cleaning cadences. How often a sensor needs cleaning depends on how often lenses
        /// are changed and where, so it's per body and user-selectable.
        static let sensorCleaningIntervalOptions: [IntervalOption] = [
            IntervalOption(label: "Off", days: 0),
            IntervalOption(label: "Monthly", days: 30),
            IntervalOption(label: "Every 3 months", days: 90),
            IntervalOption(label: "Every 6 months", days: 180),
            IntervalOption(label: "Yearly", days: 365)
        ]

        /// Default time of day for gear reminders.
        static let defaultReminderHour = 10
    }

    // MARK: - Shutter

    enum Shutter {
        /// Share of the rated shutter life at which a body is flagged as nearing it.
        static let nearEndOfLifeFraction = 0.9
    }

    // MARK: - Photos

    /// Limits applied when a picked photo is stored.
    ///
    /// Gear photos mirror to the user's private CloudKit database, so whatever is stored here is
    /// also uploaded and re-downloaded on every other device. Originals from a modern camera run
    /// to tens of megabytes, and a collection with a few photos per item would push hundreds of
    /// megabytes through the user's iCloud quota for detail no phone screen can show.
    /// `@Attribute(.externalStorage)` keeps the SQLite file small but changes none of that.
    enum Photos {
        static let thumbnailCacheCountLimit = 100
        static let thumbnailCacheByteLimit = 32 * 1024 * 1024
        /// Longest-edge cap in pixels. Comfortably above a full-screen Retina view (a 3x 430pt
        /// display is 1290px), so zooming into a serial-number plate still resolves.
        static let maxStoredPixelSize: CGFloat = 2048

        /// JPEG quality for stored photos.
        static let storageCompressionQuality: CGFloat = 0.8
    }

    // MARK: - Usage from photos

    enum PhotoUsage {
        /// The most photos one batch reads. A folder with more is read up to here, and says so.
        static let maximumPhotos = 10_000
        /// Files read between progress updates and checks for Cancel.
        static let readBatchSize = 25
        /// The most remembered matches kept (see `PhotoUsageMatchStore`).
        static let maximumRememberedMatches = 500
    }

    // MARK: - Shoots

    enum Shoots {
        /// A new shoot's length until its end is set.
        static let defaultDuration: TimeInterval = 2 * 3600
        /// How long before golden hour the heads-up can come, in minutes.
        static let goldenHourAlertChoices = [15, 30, 60, 120]
        /// Shoots further ahead than this get their heads-up on a later refresh.
        static let alertLookaheadDays = 60
        /// iOS keeps 64 pending notifications per app; leave room for gear reminders and timers.
        static let maximumShootAlerts = 12
    }

    // MARK: - User Defaults Keys

    /// Every persisted preference key, in one place.
    enum CloudForecast {
        /// How long a place's forecast is shown before it's asked for again. Apple Weather's
        /// hourly forecast doesn't change faster, and each asking counts against the app's quota.
        static let lifetime: TimeInterval = 3600
        /// Forecasts kept at once, for the session only: nothing is written to disk.
        static let maximumPlaces = 8
    }

    enum UserDefaultsKeys {
        static let lastBackupDate = "lastBackupDate"
        /// The most recent automatic-backup failure, as `["message": String, "date": Date]`;
        /// removed by the next successful backup.
        static let lastAutomaticBackupFailure = "backup.lastAutomaticFailure"

        /// Gear reminders (sensor cleaning, loans due back). The reminder *time* is per item.
        static let gearRemindersEnabled = "notifications.gearRemindersEnabled"

        // Exportable app settings (the export/import "settings" contract)
        static let hapticFeedback = "hapticFeedback"
        static let darkModePreference = "darkModePreference"
        /// A `UnitPreference` raw value: distances and temperatures in the tools.
        static let measurementUnits = "tools.measurementUnits"
        /// A `CircleOfConfusionStandard` raw value (the diagonal divisor) for depth of field.
        static let depthOfFieldStandard = "tools.depthOfFieldStandard"
        /// The light meter's calibration in EV (`Double`), added to every camera reading.
        static let lightMeterCalibration = "lightMeter.calibration"

        /// The settings keys that export writes and import is allowed to restore. Each one needs
        /// a validation rule in `ImportedSettings`; a key without one is never imported.
        static let exportableSettings: [String] = [hapticFeedback, darkModePreference, measurementUnits,
                                                    depthOfFieldStandard, lightMeterCalibration]

        // Per-device tool state, not exported: the last values typed into each calculator.
        static let toolValuesPrefix = "tools.values."
        static let plannerPlaceID = toolValuesPrefix + "sky.placeID"
        static let legacyPlannerPlace = toolValuesPrefix + "sky.place"

        /// The name last put on a report for the user's insurer. Per device, not exported.
        static let reportOwnerName = "report.ownerName"
        /// The line printed at the foot of QR labels, such as "If found: 555-0100". Per device.
        static let labelContactLine = "labels.contactLine"
        /// Which item the user said a body or lens named in photos is, as `[group key: item ID]`.
        /// Per device, not exported: a match that names a missing item is ignored.
        static let photoUsageMatches = "photoUsage.matches"
        /// Whether the cloud forecast is on (`Bool`, off until the user turns it on). Per device,
        /// not exported: turning it on is agreeing to send places to Apple Weather, which a
        /// file from another device can't do for this one.
        static let cloudForecastEnabled = "cloudForecast.enabled"
    }

    // MARK: - UI Constants

    enum UI {
        static let cornerRadius: CGFloat = 12
        static let shadowRadius: CGFloat = 4
        static let standardSpacing: CGFloat = 16
        static let compactSpacing: CGFloat = 8
    }
}
