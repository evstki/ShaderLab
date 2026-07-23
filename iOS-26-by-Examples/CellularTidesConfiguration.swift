import SwiftUI

struct CellularTidesConfiguration {
    var speed: Double
    var cellScale: Double
    var borderWidth: Double
    var lensStrength: Double
    var glow: Double
    var background: Color
    var colorA: Color
    var colorB: Color
    var edgeColor: Color

    static let `default` = CellularTidesConfiguration(
        speed: 0.75,
        cellScale: 5.5,
        borderWidth: 0.055,
        lensStrength: 0.32,
        glow: 1.1,
        background: Color(red: 0.018, green: 0.026, blue: 0.050),
        colorA: Color(red: 1.0, green: 0.25, blue: 0.12),
        colorB: Color(red: 1.0, green: 0.76, blue: 0.20),
        edgeColor: Color(red: 0.25, green: 0.95, blue: 0.90)
    )
}
