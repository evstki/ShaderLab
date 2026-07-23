import SwiftUI

struct ChladniPlateConfiguration {
    var speed: Double
    var modeA: Double
    var modeB: Double
    var sharpness: Double
    var grain: Double
    var vibration: Double
    var background: Color
    var sandColor: Color
    var glowColor: Color

    static let `default` = ChladniPlateConfiguration(
        speed: 0.55,
        modeA: 3,
        modeB: 5,
        sharpness: 16,
        grain: 0.75,
        vibration: 0.42,
        background: Color(red: 0.025, green: 0.030, blue: 0.038),
        sandColor: Color(red: 0.96, green: 0.72, blue: 0.30),
        glowColor: Color(red: 0.24, green: 0.76, blue: 1.0)
    )
}
