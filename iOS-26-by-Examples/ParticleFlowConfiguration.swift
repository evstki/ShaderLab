import SwiftUI

struct ParticleFlowConfiguration {
    var speed: Double
    var turbulence: Double
    var attraction: Double
    var damping: Double
    var particleCount: Double
    var pointSize: Double
    var background: Color
    var colorA: Color
    var colorB: Color

    static let `default` = ParticleFlowConfiguration(
        speed: 0.72,
        turbulence: 1.15,
        attraction: 0.55,
        damping: 0.965,
        particleCount: 14_000,
        pointSize: 2.2,
        background: Color(red: 0.006, green: 0.009, blue: 0.018),
        colorA: Color(red: 0.55, green: 1.0, blue: 0.22),
        colorB: Color(red: 0.66, green: 0.22, blue: 1.0)
    )
}
