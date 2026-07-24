import SwiftUI

struct OilSlickConfiguration {
    var speed: Double
    var scale: Double
    var thickness: Double
    var distortion: Double
    var ripple: Double
    var gloss: Double
    var background: Color
    var colorA: Color
    var colorB: Color
    var colorC: Color

    static let `default` = OilSlickConfiguration(
        speed: 0.32,
        scale: 3.8,
        thickness: 1.05,
        distortion: 0.86,
        ripple: 0.72,
        gloss: 0.82,
        background: Color(red: 0.008, green: 0.010, blue: 0.016),
        colorA: Color(red: 0.16, green: 0.90, blue: 1.0),
        colorB: Color(red: 1.0, green: 0.12, blue: 0.60),
        colorC: Color(red: 0.96, green: 0.82, blue: 0.12)
    )
}
