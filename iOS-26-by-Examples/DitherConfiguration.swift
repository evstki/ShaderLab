import SwiftUI

struct DitherConfiguration {
    var colorBack: Color
    var colorFront: Color
    var size: Double
    var speed: Double
    var scale: Double
    var rotation: Double
    var offsetX: Double
    var offsetY: Double

    static let `default` = DitherConfiguration(
        colorBack: Color(
            .sRGB,
            red: 191.0 / 255.0,
            green: 81.0 / 255.0,
            blue: 34.0 / 255.0
        ),
        colorFront: .black,
        size: 1.6,
        speed: 0.42,
        scale: 1.2,
        rotation: 180,
        offsetX: 0,
        offsetY: -0.34
    )
}
