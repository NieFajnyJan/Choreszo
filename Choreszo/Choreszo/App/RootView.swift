//
//  RootView.swift
//  Choreszo
//

import SwiftUI

/// The app's top-level view.
///
/// For now this is a placeholder. Later it decides between the first-run
/// setup and the main tabs (see issues #11 and #12).
struct RootView: View {
    /// Placeholder count, only here to show the plural example below.
    var choreCount = 0

    var body: some View {
        // Reference example for localized plurals: the key "%lld chores" has
        // plural variants in Localizable.xcstrings (Polish: one / few / many).
        // Copy this pattern for every count; never build plurals by hand.
        Text("\(choreCount) chores")
            .foregroundStyle(.secondary)
    }
}

#Preview("English") {
    VStack {
        ForEach([0, 1, 2, 5, 22], id: \.self) { RootView(choreCount: $0) }
    }
}

#Preview("Polish") {
    VStack {
        ForEach([0, 1, 2, 5, 12, 22], id: \.self) { RootView(choreCount: $0) }
    }
    .environment(\.locale, Locale(identifier: "pl"))
}
