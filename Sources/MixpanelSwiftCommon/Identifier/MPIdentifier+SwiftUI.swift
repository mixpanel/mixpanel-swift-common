//
//  MPIdentifier+SwiftUI.swift
//  MixpanelSwiftCommon
//
//  Copyright © 2026 Mixpanel. All rights reserved.
//

#if canImport(SwiftUI) && canImport(UIKit)
import SwiftUI
import UIKit

struct MPIdentifierMarkerRepresentable: UIViewRepresentable {
    let identifier: String

    func makeUIView(context: Context) -> MPIdentifierMarkerView {
        let marker = MPIdentifierMarkerView()
        marker.mpIdentifier = identifier
        return marker
    }

    func updateUIView(_ marker: MPIdentifierMarkerView, context: Context) {
        marker.mpIdentifier = identifier
    }
}

extension View {
    /// Names this view for the Mixpanel SDKs, for example so a session replay rule can refer to it.
    ///
    /// SwiftUI does not expose `accessibilityIdentifier` to code outside the accessibility
    /// system, so the identifier is carried by an invisible view placed behind this one.
    /// The identifier is cleaned with ``MPIdentifier/sanitized(_:)`` and may leave the device in
    /// clear text, so do not put personal data in it.
    ///
    /// ```swift
    /// TextField("Card number", text: $number).mpIdentifier("card_number")
    /// ```
    public func mpIdentifier(_ identifier: String) -> some View {
        background(MPIdentifierMarkerRepresentable(identifier: identifier))
    }
}
#endif
