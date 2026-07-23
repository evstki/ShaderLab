import SwiftUI

struct KaleidoscopeConfiguration {
    var speed: Double
    var symmetry: Double
    var zoom: Double
    var rotation: Double
    var detail: Double
    var edgeGlow: Double
    var background: Color
    var colorA: Color
    var colorB: Color
    var colorC: Color

    static let `default` = KaleidoscopeConfiguration(
        speed: 0.7,
        symmetry: 7,
        zoom: 1.25,
        rotation: 0.32,
        detail: 10,
        edgeGlow: 0.85,
        background: Color(red: 0.010, green: 0.004, blue: 0.026),
        colorA: Color(red: 1.0, green: 0.20, blue: 0.38),
        colorB: Color(red: 0.52, green: 0.20, blue: 1.0),
        colorC: Color(red: 0.08, green: 0.92, blue: 0.88)
    )
}
