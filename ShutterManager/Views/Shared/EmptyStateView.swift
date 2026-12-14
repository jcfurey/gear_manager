//
//  EmptyStateView.swift
//  ShutterManager
//
//  Shared empty-state placeholder and the app's predefined empty states.
//

import SwiftUI

/// Empty-state placeholder with an icon, title and description.
/// Use the static factories below for the app's predefined empty states.
struct EmptyStateView: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 20) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)
                .accessibilityHidden(true)   // decorative; VoiceOver otherwise reads the symbol name
            
            // Title
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            // Description
            Text(description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

// MARK: - Predefined Empty States

extension EmptyStateView {
    
    // MARK: - Inventory Empty States

    static func noGearItems(addGear: @escaping () -> Void, fromPhotos: @escaping () -> Void) -> some View {
        ContentUnavailableView {
            Label("No Gear Yet", systemImage: "camera")
        } description: {
            Text("Add an item by hand or find cameras and lenses in photos you’ve taken.")
        } actions: {
            VStack(spacing: 12) {
                Button {
                    HapticFeedbackManager.shared.buttonTap()
                    addGear()
                } label: {
                    Label("Add Gear", systemImage: "plus")
                        .foregroundStyle(Color(uiColor: .systemBackground))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("emptyAddGearButton")

                Button {
                    HapticFeedbackManager.shared.buttonTap()
                    fromPhotos()
                } label: {
                    Label("Add Gear from Photos", systemImage: "photo.stack").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("addGearFromPhotosButton")
            }
            .frame(maxWidth: 320)
            .controlSize(.large)
        }
    }

    static func noMaintenanceRecords() -> EmptyStateView {
        EmptyStateView(
            icon: "wrench.and.screwdriver",
            title: "No Maintenance History",
            description: "Log sensor cleanings, firmware updates and repairs to keep a service history."
        )
    }

    static func noPhotos() -> EmptyStateView {
        EmptyStateView(
            icon: "photo.on.rectangle.angled",
            title: "No Photos",
            description: "Add photos of your gear, its serial number and its condition."
        )
    }

    // MARK: - Settings Empty States
    
    static func noBackups() -> EmptyStateView {
        EmptyStateView(
            icon: "externaldrive",
            title: "No Backups",
            description: "Create backups to protect your data and enable easy restoration if needed."
        )
    }
    
    // MARK: - Search Empty States
    
    static func noSearchResults(searchTerm: String) -> EmptyStateView {
        EmptyStateView(
            icon: "magnifyingglass",
            title: "No Results Found",
            description: "No items match '\(searchTerm)'. Try adjusting your search or filters."
        )
    }
    
    // MARK: - Generic Empty State
    
    static func generic(
        icon: String = "tray",
        title: String = "Nothing Here Yet",
        description: String = "Add items to get started."
    ) -> EmptyStateView {
        EmptyStateView(
            icon: icon,
            title: title,
            description: description
        )
    }
}

// MARK: - Preview

#Preview("No Gear Items") {
    EmptyStateView.noGearItems(addGear: {}, fromPhotos: {})
}

#Preview("No Search Results") {
    EmptyStateView.noSearchResults(searchTerm: "Leica")
}

#Preview("Generic") {
    EmptyStateView.generic()
}
