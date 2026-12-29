// Regression coverage for compact system indicator sizing.
import Foundation

var checks = 0
var failures = 0
func check(_ condition: Bool, _ message: String) {
    checks += 1
    if !condition { failures += 1; print("FAIL: " + message) }
}
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.0001 }

for hasNotch in [false, true] {
    for pet in [false, true] {
        for preferred in [SystemIndicatorLayout.barWidth, SystemIndicatorLayout.batteryWidth] {
            for percent in stride(from: 0, through: 100, by: 5) {
                let scale = CGFloat(percent) / 100
                let center: CGFloat = hasNotch ? 200 : max(pet ? 96 : 36, 36 + 144 * scale)
                let wing = max(28, 60 * scale)
                let padding = 4 + 6 * scale
                let baseline = center + wing * 2
                let tag = "notch=\(hasNotch) pet=\(pet) indicator=\(preferred) width=\(percent)%"
                for behavior in SystemIndicatorBehavior.allCases {
                    let l = SystemIndicatorLayout(wing: wing, center: center, padding: padding,
                                                  hasNotch: hasNotch, preferredWidth: preferred, behavior: behavior)
                    check(l.indicatorWidth + padding <= l.trailingWing + 0.0001, "trailing fits " + tag)
                    check(l.leadingWing - padding >= 20, "speaker fits " + tag)
                    check(l.indicatorWidth >= 20 && l.indicatorWidth <= preferred, "indicator remains usable " + tag)
                    check(l.centerWidth >= 0, "center nonnegative " + tag)
                    if hasNotch { check(near(l.centerWidth, center), "hardware notch protected " + tag) }
                    if behavior == .adaptive {
                        check(near(l.width, baseline), "adaptive preserves width " + tag)
                        if !hasNotch { check(near(l.indicatorWidth, preferred), "virtual center preserves full indicator " + tag) }
                    } else {
                        check(near(l.indicatorWidth, preferred), "expansion preserves full indicator " + tag)
                        check(near(l.width, baseline + 2 * max(0, preferred + padding - wing)), "minimal symmetric expansion " + tag)
                        check(near(l.centerWidth, center), "expansion preserves center " + tag)
                    }
                    if percent == 100 {
                        check(near(l.width, baseline) && near(l.trailingWing, wing) && near(l.indicatorWidth, preferred), "full width unchanged " + tag)
                    }
                }
            }
        }
    }
}
print("System indicator layout: \(checks - failures)/\(checks) checks passed; \(failures) failed")
exit(failures == 0 ? 0 : 1)
