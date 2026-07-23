import SwiftUI

struct JuliaBloomConfiguration {
    var speed: Double
    var zoom: Double
    var iterations: Double
    var rotation: Double
    var glow: Double
    var background: Color
    var colorA: Color
    var colorB: Color

    static let `default` = JuliaBloomConfiguration(
        speed: 0.32,
        zoom: 1.25,
        iterations: 52,
        rotation: 0.18,
        glow: 1.25,
        background: Color(red: 0.012, green: 0.008, blue: 0.025),
        colorA: Color(red: 0.34, green: 0.12, blue: 1.0),
        colorB: Color(red: 1.0, green: 0.36, blue: 0.12)
    )
}
