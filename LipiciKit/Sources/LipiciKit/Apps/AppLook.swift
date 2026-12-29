import CoreGraphics

/// How an app looks in the list.
struct AppLook: Equatable {
    /// Is nil in the unlikely case that macOS cannot draw the icon.
    let icon: CGImage?
    let color: RGB
}
