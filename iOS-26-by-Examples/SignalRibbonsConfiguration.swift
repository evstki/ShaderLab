import SwiftUI

struct SignalRibbonsConfiguration {
    var speed: Double
    var ribbonCount: Double
    var frequency: Double
    var amplitude: Double
    var thickness: Double
    var bloom: Double
    var background: Color
    var colorA: Color
    var colorB: Color

    static let `default` = SignalRibbonsConfiguration(
        speed: 0.8,
        ribbonCount: 6,
        frequency: 2.3,
        amplitude: 0.26,
        thickness: 0.012,
        bloom: 1.25,
        background: Color(red: 0.018, green: 0.012, blue: 0.045),
        colorA: Color(red: 1, green: 0.24, blue: 0.58),
        colorB: Color(red: 0.18, green: 0.72, blue: 1)
    )
}
