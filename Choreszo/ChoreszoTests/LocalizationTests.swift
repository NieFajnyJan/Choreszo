//
//  LocalizationTests.swift
//  ChoreszoTests
//

import Foundation
import Testing

/// Checks the String Catalog ships English and Polish, with correct plurals.
struct LocalizationTests {
    /// The app bundle. Tests run inside the app, so `Bundle.main` is Choreszo.app.
    private let app = Bundle.main

    private func bundle(for language: String) throws -> Bundle {
        let path = try #require(app.path(forResource: language, ofType: "lproj"),
                                "No \(language).lproj in the app bundle")
        return try #require(Bundle(path: path))
    }

    private func chores(_ count: Int, _ language: String) throws -> String {
        String(localized: "\(count) chores",
               bundle: try bundle(for: language),
               locale: Locale(identifier: language))
    }

    @Test func appIsLocalizedInEnglishAndPolish() {
        #expect(Set(app.localizations).isSuperset(of: ["en", "pl"]))
    }

    @Test(arguments: [
        (0, "0 chores"), (1, "1 chore"), (2, "2 chores"), (5, "5 chores"), (22, "22 chores"),
    ])
    func englishPlurals(count: Int, expected: String) throws {
        #expect(try chores(count, "en") == expected)
    }

    @Test(arguments: [
        (0, "0 obowiązków"), (1, "1 obowiązek"), (2, "2 obowiązki"), (5, "5 obowiązków"),
        (12, "12 obowiązków"), (22, "22 obowiązki"), (101, "101 obowiązków"),
    ])
    func polishPlurals(count: Int, expected: String) throws {
        #expect(try chores(count, "pl") == expected)
    }

    @Test func displayNameIsLocalized() throws {
        let key = "CFBundleDisplayName"
        // English (the development language) comes straight from Info.plist…
        #expect(app.object(forInfoDictionaryKey: key) as? String == "Choreszo")
        // …and Polish from pl.lproj/InfoPlist.strings, built from InfoPlist.xcstrings.
        let polish = try bundle(for: "pl").localizedString(forKey: key, value: nil, table: "InfoPlist")
        #expect(polish == "Choreszo")
    }
}
