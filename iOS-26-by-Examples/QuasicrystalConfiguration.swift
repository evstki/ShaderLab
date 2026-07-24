import SwiftUI

struct QuasicrystalConfiguration {
    var speed: Double
    var scale: Double
    var symmetry: Double
    var contrast: Double
    var warp: Double
    var vortex: Double
    var glow: Double
    var background: Color
    var colorA: Color
    var colorB: Color
    var colorC: Color

    static let `default` = QuasicrystalConfiguration(
        speed: 0.42,
        scale: 7.2,
        symmetry: 7,
        contrast: 1.35,
        warp: 0.58,
        vortex: 0.72,
        glow: 0.78,
        background: Color(red: 0.008, green: 0.006, blue: 0.025),
        colorA: Color(red: 0.10, green: 0.94, blue: 1.0),
        colorB: Color(red: 0.94, green: 0.12, blue: 0.88),
        colorC: Color(red: 1.0, green: 0.72, blue: 0.12)
    )
}
