import SwiftUI

struct GlassOrbitConfiguration {
    var speed: Double
    var ringRadius: Double
    var tubeRadius: Double
    var distortion: Double
    var glow: Double
    var background: Color
    var glassColor: Color
    var highlightColor: Color

    static let `default` = GlassOrbitConfiguration(
        speed: 0.7,
        ringRadius: 0.88,
        tubeRadius: 0.28,
        distortion: 0.12,
        glow: 1.15,
        background: Color(red: 0.012, green: 0.014, blue: 0.026),
        glassColor: Color(red: 0.35, green: 0.20, blue: 0.95),
        highlightColor: Color(red: 0.25, green: 0.94, blue: 1)
    )
}
