import AppKit

// Additional effect utilities and helpers

extension NSScreen {
    /// The primary display's visible frame (excluding menu bar/dock)
    static var mainVisibleFrame: CGRect {
        NSScreen.main?.visibleFrame ?? .zero
    }
}

extension CGFloat {
    /// Random value for effect jitter
    static func jitter(_ range: CGFloat) -> CGFloat {
        CGFloat.random(in: -range...range)
    }
}
