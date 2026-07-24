import SwiftUI

struct SupershapeConfiguration {
    var speed: Double
    var symmetry: Double
    var n1: Double
    var n2: Double
    var n3: Double
    var layers: Double
    var lineWidth: Double
    var twist: Double
    var radius: Double
    var background: Color
    var colorA: Color
    var colorB: Color
    var colorC: Color

    static let `default` = SupershapeConfiguration(
        speed: 0.34,
        symmetry: 7,
        n1: 0.34,
        n2: 0.82,
        n3: 0.82,
        layers: 6,
        lineWidth: 0.032,
        twist: 0.42,
        radius: 0.76,
        background: Color(red: 0.012, green: 0.005, blue: 0.028),
        colorA: Color(red: 0.96, green: 0.16, blue: 0.70),
        colorB: Color(red: 0.30, green: 0.86, blue: 1.0),
        colorC: Color(red: 0.78, green: 0.42, blue: 1.0)
    )
}
