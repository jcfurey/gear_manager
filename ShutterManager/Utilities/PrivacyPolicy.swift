//
//  PrivacyPolicy.swift
//  ShutterManager
//
//  The privacy policy text, in one place: the in-app screen shows it, and docs/PRIVACY.md is the
//  same text as Markdown for the public page App Store Connect links to. Foundation-only, so a
//  test (on Linux too) checks that the file still matches.
//

import Foundation

enum PrivacyPolicy {
    static let appName = "Shutter Manager"
    static let contactEmail = "jcfurey@furey-labs.com"
    static let lastUpdated = "December 14, 2026"

    struct Section: Hashable {
        let title: String
        /// Paragraphs and "• " bullet lines, separated by newlines.
        let body: String
    }

    /// Keep these in step with what the app does: every new permission, network connection or
    /// type of data needs a line here. Then regenerate docs/PRIVACY.md (see `markdown`).
    static let sections: [Section] = [
        Section(title: "What the App Stores", body: """
            \(appName) has no account system, no ads, no analytics and no tracking. Your library is stored on your device and, when iCloud is on, in your own private iCloud database:

            • Gear you enter: makes, models, serial numbers, specifications, values and notes
            • Photos you add to your gear
            • Maintenance history, shutter counts and loans
            • Development recipes and places you save
            • Shoots you plan or log, with their places, clients, shot lists and packing ticks
            • Kits, shot-list templates and film rolls
            • App settings
            """),
        Section(title: "Where It Goes", body: """
            • Your library is stored with Apple's SwiftData and, when iCloud is on, synced to your private iCloud database (CloudKit). The developer runs no servers and can't see it.
            • Exports and backups go only where you send them. Local backups include photos by default and can keep records you later delete.
            • Recovery tools can export the stored database and photos; nothing is sent automatically.
            • The report for your insurer and QR labels are PDFs made on your device, and go only where you send or print them. A label's code holds only an ID that your own library can look up.
            """),
        Section(title: "Camera and Photos", body: """
            • The camera is used to scan barcodes and as a light meter. Frames are processed on your device and never stored or sent; the light meter reads only the camera's exposure settings.
            • Photos are chosen with the system photo picker; the app can't see the rest of your library and never saves to it.
            • "Fill from a Photo", "Add Gear from Photos" and "Usage from Photos" read camera and lens details from photo metadata on your device. The app doesn't keep the photos you use for these tools.
            • When you match a camera or lens to an inventory item in "Usage from Photos", the app remembers that match on this device for future batches.
            • "Add Gear from Photos" and "Usage from Photos" can also read image files or a folder you choose in the system file picker. They read only the files you choose.
            • Gear photos are resized before they're stored, and their location data is removed.
            """),
        Section(title: "Location and Maps", body: """
            • Shutter Manager reads your location only when you tap "Use My Location" in a sky planner or while editing a shoot, and only while the app is open. The planners use it on your device to work out sun, moon and Milky Way times. Unsaved selections stay in memory for the session.
            • Saving a place or a shoot with a location saves its coordinates in your library. These sync to your private iCloud database when iCloud is on. The planners remember a saved place by its ID.
            • Maps, place search and place names come from Apple Maps (MapKit). Searches you type, and the points you pick on the map, are sent to Apple to find places and their names.
            • The cloud forecast is off until you turn it on, in a planner, on a shoot or in Settings. While it's on, the planners and your coming shoots get the forecast for the place they show from Apple Weather (WeatherKit): that place's position, rounded to about a kilometre, is sent to Apple. That includes your own location when it's the place you chose with "Use My Location". Apple says it uses the position only to provide the forecast and doesn't link it to you. Forecasts are kept only while the app is open, never stored or synced. Turn it off in Settings at any time.
            """),
        Section(title: "Notifications", body: """
            Reminders for sensor cleanings and loans due back, alerts for running exposure and development timers, and golden-hour heads-ups for shoots you plan are scheduled on your device. A running timer also shows on the Lock Screen and in the Dynamic Island, with the name you gave the exposure or recipe. Nothing is sent to a server.
            """),
        Section(title: "Other Services", body: """
            • The product scanner recognizes UPC and EAN barcodes on your device. "Use This Code" and manual entry add a number to your draft without a lookup. The label scanner reads QR labels locally.
            • "Look Up Product" sends the displayed number to UPCitemdb (upcitemdb.com). "Load Product Photo" downloads a photo from the host shown. These services receive your IP address and may keep request logs.
            • Marketplace searches and your reference links open in your browser, and searches include the make and model shown.
            • Tip Jar purchases go through Apple; the app never sees payment details.
            """),
        Section(title: "Deleting Your Data", body: """
            • Delete any item, along with its photos and history.
            • Clear all data from Settings.
            • Delete local backups and exported copies separately if you no longer want them.
            • Uninstalling removes the app's data from that device. With iCloud on, your data stays in your private iCloud until you remove it in iCloud settings.
            """),
        Section(title: "Contact", body: """
            \(appName) is made by Furey Labs. Questions about this policy: \(contactEmail)
            """)
    ]

    static let closingNote = "This policy may change as the app does; significant changes will be noted in the app."

    /// The policy as Markdown: the contents of docs/PRIVACY.md. After changing the text, write
    /// this out to that file (the Linux test script prints it with `--print-privacy-policy`).
    static var markdown: String {
        var lines = ["# \(appName) Privacy Policy", "", "Last updated: \(lastUpdated)", ""]
        for section in sections {
            lines += ["## \(section.title)", ""]
            lines += section.body.components(separatedBy: "\n").map { line in
                line.hasPrefix("• ") ? "- " + line.dropFirst(2) : line
            }
            lines.append("")
        }
        lines += ["_\(closingNote)_", ""]
        return lines.joined(separator: "\n")
    }
}
