import SwiftUI

struct ChromeMatterConfiguration {
    var speed: Double
    var steps: Double
    var twist: Double
    var cameraDistance: Double
    var reflectivity: Double
    var rimGlow: Double
    var background: Color
    var reflectionA: Color
    var reflectionB: Color

    static let `default` = ChromeMatterConfiguration(
        speed: 0.55,
        steps: 42,
        twist: 1.8,
        cameraDistance: 3.1,
        reflectivity: 0.92,
        rimGlow: 0.72,
        background: Color(red: 0.008, green: 0.006, blue: 0.018),
        reflectionA: Color(red: 0.14, green: 0.82, blue: 1.0),
        reflectionB: Color(red: 1.0, green: 0.16, blue: 0.62)
    )
}
