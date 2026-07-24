import SwiftUI

struct NeonFoldConfiguration {
    var speed: Double
    var layers: Double
    var folds: Double
    var lineWidth: Double
    var rotation: Double
    var pulse: Double
    var bloom: Double
    var background: Color
    var colorA: Color
    var colorB: Color

    static let `default` = NeonFoldConfiguration(
        speed: 0.58,
        layers: 10,
        folds: 6,
        lineWidth: 0.026,
        rotation: 0.42,
        pulse: 0.78,
        bloom: 0.88,
        background: Color(red: 0.002, green: 0.004, blue: 0.014),
        colorA: Color(red: 0.12, green: 0.94, blue: 1.0),
        colorB: Color(red: 1.0, green: 0.12, blue: 0.70)
    )
}
