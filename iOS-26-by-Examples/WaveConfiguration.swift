import SwiftUI

struct WaveConfiguration {
    var palette: WavePalette
    var speed: Double
    var strength: Double
    var softness: Double

    static let `default` = WaveConfiguration(
        palette: .default,
        speed: 1,
        strength: 0.78,
        softness: 0.72
    )
}

struct WavePalette {
    var topLeading: Color
    var topTrailing: Color
    var bottomLeading: Color
    var bottomTrailing: Color

    static let `default` = WavePalette(
        topLeading: Color(red: 0.16, green: 0.01, blue: 0.82),
        topTrailing: Color(red: 0.72, green: 0.18, blue: 0.88),
        bottomLeading: Color(red: 0.02, green: 0.23, blue: 1.00),
        bottomTrailing: Color(red: 1.00, green: 0.04, blue: 0.39)
    )
}
