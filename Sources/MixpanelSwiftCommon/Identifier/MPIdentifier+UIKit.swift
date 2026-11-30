//
//  MPIdentifier+UIKit.swift
//  MixpanelSwiftCommon
//
//  Copyright © 2026 Mixpanel. All rights reserved.
//

#if canImport(UIKit)
import ObjectiveC
import UIKit

private var mpIdentifierKey: UInt8 = 0

extension UIView {
    /// The identifier the Mixpanel SDKs use to refer to this view.
    ///
    /// Set it on any view the app wants to name. The value is cleaned with
    /// ``MPIdentifier/sanitized(_:)``. Use `.mpIdentifier(_:)` on SwiftUI views.
    public var mpIdentifier: String? {
        get { objc_getAssociatedObject(self, &mpIdentifierKey) as? String }
        set {
            objc_setAssociatedObject(
                self, &mpIdentifierKey, MPIdentifier.sanitized(newValue),
                .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// The identifier an SDK should report for this view: ``mpIdentifier``, then
    /// `accessibilityIdentifier`.
    public var mpResolvedIdentifier: String? {
        mpIdentifier ?? MPIdentifier.sanitized(accessibilityIdentifier)
    }
}

/// An invisible view the SwiftUI `.mpIdentifier(_:)` modifier plants behind its content. It has
/// the same bounds as the content and carries the identifier in ``UIView/mpIdentifier``, because
/// SwiftUI does not put identifiers on the UIKit views it renders into.
public final class MPIdentifierMarkerView: UIView {
    public override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
    }
}
#endif
