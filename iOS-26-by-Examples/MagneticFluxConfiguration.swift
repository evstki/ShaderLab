import SwiftUI

struct MagneticFluxConfiguration {
    var speed: Double
    var cellSize: Double
    var glyphLength: Double
    var thickness: Double
    var fieldStrength: Double
    var orbitRadius: Double
    var contourGlow: Double
    var background: Color
    var northColor: Color
    var southColor: Color

    static let `default` = MagneticFluxConfiguration(
        speed: 0.65,
        cellSize: 15,
        glyphLength: 0.39,
        thickness: 0.055,
        fieldStrength: 1.15,
        orbitRadius: 0.38,
        contourGlow: 0.55,
        background: Color(red: 0.006, green: 0.014, blue: 0.022),
        northColor: Color(red: 0.18, green: 0.92, blue: 1.0),
        southColor: Color(red: 1.0, green: 0.20, blue: 0.48)
    )
}
