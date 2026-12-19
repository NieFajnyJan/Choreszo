//
//  SmokeTests.swift
//  ChoreszoTests
//

import Testing
@testable import Choreszo

/// Proves the test target is wired up: it builds, links against the app
/// module and runs. Real tests start with the domain logic in Phase 1.
struct SmokeTests {
    @Test @MainActor
    func appModuleIsReachable() {
        let root = RootView()
        #expect(String(describing: type(of: root)) == "RootView")
    }
}
