import SwiftUI

struct EventHorizonConfiguration {
    var speed: Double
    var gravity: Double
    var horizonRadius: Double
    var diskRadius: Double
    var diskTilt: Double
    var starDensity: Double
    var flare: Double
    var background: Color
    var hotColor: Color
    var coolColor: Color

    static let `default` = EventHorizonConfiguration(
        speed: 0.45,
        gravity: 0.9,
        horizonRadius: 0.18,
        diskRadius: 0.68,
        diskTilt: 24,
        starDensity: 28,
        flare: 0.82,
        background: Color(red: 0.002, green: 0.004, blue: 0.014),
        hotColor: Color(red: 1.0, green: 0.34, blue: 0.05),
        coolColor: Color(red: 0.20, green: 0.78, blue: 1.0)
    )
}
