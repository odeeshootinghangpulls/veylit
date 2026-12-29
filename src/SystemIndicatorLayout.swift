import Foundation

/// How system indicators fit the user's chosen resting island width.
enum SystemIndicatorBehavior: String, CaseIterable {
    case adaptive, temporaryExpansion
}

/// Shared by the compact view and the window sizing calculation.
struct SystemIndicatorLayout {
    static let barWidth: CGFloat = 34
    static let batteryWidth: CGFloat = 36
    let leadingWing: CGFloat
    let centerWidth: CGFloat
    let trailingWing: CGFloat
    let padding: CGFloat
    let indicatorWidth: CGFloat
    var width: CGFloat { leadingWing + centerWidth + trailingWing }

    init(wing: CGFloat, center: CGFloat, padding: CGFloat, hasNotch: Bool,
         preferredWidth: CGFloat, behavior: SystemIndicatorBehavior) {
        self.padding = padding
        let required = preferredWidth + padding
        switch behavior {
        case .adaptive:
            // Only the virtual notch can lend its empty center to the indicator.
            let borrowed = hasNotch ? 0 : min(center, max(0, required - wing))
            leadingWing = wing
            centerWidth = center - borrowed
            trailingWing = wing + borrowed
        case .temporaryExpansion:
            // Keep the island centered on the hardware notch and expand only as needed.
            leadingWing = max(wing, required)
            centerWidth = center
            trailingWing = leadingWing
        }
        indicatorWidth = min(preferredWidth, max(0, trailingWing - padding))
    }
}
