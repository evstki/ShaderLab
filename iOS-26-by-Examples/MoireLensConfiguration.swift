import SwiftUI

struct MoireLensConfiguration {
    var speed: Double
    var frequency: Double
    var angleGap: Double
    var lineWidth: Double
    var lensRadius: Double
    var lensStrength: Double
    var drift: Double
    var background: Color
    var colorA: Color
    var colorB: Color

    static let `default` = MoireLensConfiguration(
        speed: 0.75,
        frequency: 24,
        angleGap: 7,
        lineWidth: 0.12,
        lensRadius: 0.42,
        lensStrength: 0.72,
        drift: 0.55,
        background: Color(red: 0.005, green: 0.006, blue: 0.015),
        colorA: Color(red: 0.20, green: 0.94, blue: 1.0),
        colorB: Color(red: 1.0, green: 0.16, blue: 0.58)
    )
}
