//
//  MPIdentifier.swift
//  MixpanelSwiftCommon
//
//  Copyright © 2026 Mixpanel. All rights reserved.
//

import Foundation

/// Rules for the identifiers the Mixpanel SDKs use to name a view across sessions and releases.
///
/// An app gives a view an identifier with `UIView.mpIdentifier` or the SwiftUI
/// `.mpIdentifier(_:)` modifier. Identifiers are developer-authored and leave the device in
/// clear text (for example in session replay wireframes), so they are cleaned and capped here.
public enum MPIdentifier {
    /// The most characters an identifier keeps.
    public static let maxLength = 128

    /// Removes control characters and keeps at most ``maxLength`` characters.
    ///
    /// - parameter raw: the identifier as the app wrote it
    /// - returns: the cleaned identifier, or nil when nothing is left
    public static func sanitized(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let scalars = raw.unicodeScalars.filter { !CharacterSet.controlCharacters.contains($0) }
        let capped = scalars.prefix(maxLength)
        guard !capped.isEmpty else { return nil }
        var cleaned = String.UnicodeScalarView()
        cleaned.append(contentsOf: capped)
        return String(cleaned)
    }
}

/// Matches identifiers against a pattern where `*` stands for any run of characters, including
/// none. Matching is case-sensitive, compares Unicode scalars, and treats every other character
/// literally. The Android and dashboard implementations share the same test vectors.
public enum MPIdentifierPattern {
    private static let wildcard: Unicode.Scalar = "*"

    /// - parameter pattern: the pattern, for example `card_*`. An empty pattern matches nothing.
    /// - parameter identifier: the identifier to test
    public static func matches(_ pattern: String, _ identifier: String) -> Bool {
        let patternScalars = Array(pattern.unicodeScalars)
        guard !patternScalars.isEmpty else { return false }
        let identifierScalars = Array(identifier.unicodeScalars)

        var patternIndex = 0
        var identifierIndex = 0
        var lastWildcardIndex: Int?
        var wildcardResumeIndex = 0

        while identifierIndex < identifierScalars.count {
            if patternIndex < patternScalars.count, patternScalars[patternIndex] == wildcard {
                lastWildcardIndex = patternIndex
                wildcardResumeIndex = identifierIndex
                patternIndex += 1
            } else if patternIndex < patternScalars.count,
                patternScalars[patternIndex] == identifierScalars[identifierIndex]
            {
                patternIndex += 1
                identifierIndex += 1
            } else if let lastWildcardIndex {
                patternIndex = lastWildcardIndex + 1
                wildcardResumeIndex += 1
                identifierIndex = wildcardResumeIndex
            } else {
                return false
            }
        }

        while patternIndex < patternScalars.count, patternScalars[patternIndex] == wildcard {
            patternIndex += 1
        }
        return patternIndex == patternScalars.count
    }
}
