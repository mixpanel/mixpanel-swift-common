//
//  MPIdentifierTests.swift
//  MixpanelSwiftCommon
//

import Foundation
import Testing

@testable import MixpanelSwiftCommon

#if canImport(SwiftUI) && canImport(UIKit)
import SwiftUI
#endif
#if canImport(UIKit)
import UIKit
#endif

@Suite("MPIdentifier Tests")
struct MPIdentifierTests {

    @Test("Nil and empty identifiers are dropped")
    func testSanitizedDropsEmpty() {
        #expect(MPIdentifier.sanitized(nil) == nil)
        #expect(MPIdentifier.sanitized("") == nil)
        #expect(MPIdentifier.sanitized("\n\t") == nil)
    }

    @Test("Control characters are removed")
    func testSanitizedRemovesControlCharacters() {
        #expect(MPIdentifier.sanitized("card\u{0}_num\nber") == "card_number")
    }

    @Test("Identifiers are capped at the maximum length")
    func testSanitizedCapsLength() {
        let long = String(repeating: "a", count: MPIdentifier.maxLength + 50)
        #expect(MPIdentifier.sanitized(long)?.count == MPIdentifier.maxLength)
        let exact = String(repeating: "b", count: MPIdentifier.maxLength)
        #expect(MPIdentifier.sanitized(exact) == exact)
    }
}

@Suite("MPIdentifierPattern Tests")
struct MPIdentifierPatternTests {

    struct Vector: Sendable {
        let pattern: String
        let identifier: String
        let expected: Bool
    }

    static let vectors: [Vector] = [
        Vector(pattern: "card_*", identifier: "card_number", expected: true),
        Vector(pattern: "card_*", identifier: "card_", expected: true),
        Vector(pattern: "card_*", identifier: "card", expected: false),
        Vector(pattern: "*_btn", identifier: "submit_btn", expected: true),
        Vector(pattern: "*_btn", identifier: "submit_button", expected: false),
        Vector(pattern: "a*c", identifier: "abc", expected: true),
        Vector(pattern: "a*c", identifier: "ac", expected: true),
        Vector(pattern: "a*c", identifier: "abd", expected: false),
        Vector(pattern: "a*b*c", identifier: "axxbyyc", expected: true),
        Vector(pattern: "a*b*c", identifier: "axxcyyb", expected: false),
        Vector(pattern: "exact", identifier: "exact", expected: true),
        Vector(pattern: "exact", identifier: "Exact", expected: false),
        Vector(pattern: "exact", identifier: "exactly", expected: false),
        Vector(pattern: "*", identifier: "anything", expected: true),
        Vector(pattern: "**", identifier: "anything", expected: true),
        Vector(pattern: "a.b", identifier: "aXb", expected: false),
        Vector(pattern: "a.b", identifier: "a.b", expected: true),
        Vector(pattern: "a?b", identifier: "axb", expected: false),
        Vector(pattern: "", identifier: "anything", expected: false),
    ]

    @Test("Matches the shared pattern vectors", arguments: vectors)
    func testVectors(vector: Vector) {
        #expect(
            MPIdentifierPattern.matches(vector.pattern, vector.identifier) == vector.expected,
            "pattern \(vector.pattern) against \(vector.identifier)")
    }
}

#if canImport(UIKit)
@Suite("MPIdentifier UIKit Tests")
@MainActor
struct MPIdentifierUIKitTests {

    @Test("The identifier round-trips and is cleaned")
    func testPropertyRoundTrip() {
        let view = UIView()
        #expect(view.mpIdentifier == nil)
        view.mpIdentifier = "pay\u{0}_button"
        #expect(view.mpIdentifier == "pay_button")
        view.mpIdentifier = nil
        #expect(view.mpIdentifier == nil)
    }

    @Test("The resolved identifier prefers mpIdentifier over accessibilityIdentifier")
    func testResolvedIdentifierOrder() {
        let view = UIView()
        #expect(view.mpResolvedIdentifier == nil)
        view.accessibilityIdentifier = "ax_id"
        #expect(view.mpResolvedIdentifier == "ax_id")
        view.mpIdentifier = "mp_id"
        #expect(view.mpResolvedIdentifier == "mp_id")
    }

    @Test("The marker view is invisible to touch and accessibility")
    func testMarkerViewDefaults() {
        let marker = MPIdentifierMarkerView()
        #expect(marker.isUserInteractionEnabled == false)
        #expect(marker.isAccessibilityElement == false)
    }

    #if canImport(SwiftUI)
    @Test("The SwiftUI modifier plants a marker with the content's bounds")
    func testSwiftUIModifierPlantsMarker() async throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let host = UIHostingController(
            rootView: Text("Welcome").mpIdentifier("welcome_title"))
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.frame = window.bounds
        for _ in 0..<10 {
            host.view.layoutIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }

        func markers(in view: UIView) -> [MPIdentifierMarkerView] {
            let own = (view as? MPIdentifierMarkerView).map { [$0] } ?? []
            return own + view.subviews.flatMap { markers(in: $0) }
        }

        let found = markers(in: host.view)
        #expect(found.count == 1)
        #expect(found.first?.mpIdentifier == "welcome_title")
        let bounds = try #require(found.first).convert(found[0].bounds, to: window)
        #expect(bounds.width > 0 && bounds.height > 0)
    }
    #endif
}
#endif
