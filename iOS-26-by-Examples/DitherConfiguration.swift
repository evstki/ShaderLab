import SwiftUI

struct DitherConfiguration {
    var palette: DitherPalette
    var speed: Double
    var noiseScale: Double
    var warpStrength: Double
    var boundaryHeight: Double
    var boundaryRoughness: Double
    var edgeSoftness: Double
    var ditherCellSize: Double
    var ditherThreshold: Double
    var ditherSpread: Double
    var accentDensity: Double
    var trailLifetime: Double
    var trailSize: Double

    static let `default` = DitherConfiguration(
        palette: .default,
        speed: 1,
        noiseScale: 3.15,
        warpStrength: 1.35,
        boundaryHeight: 0.49,
        boundaryRoughness: 0.16,
        edgeSoftness: 1,
        ditherCellSize: 2,
        ditherThreshold: 0.16,
        ditherSpread: 1,
        accentDensity: 0.0125,
        trailLifetime: 1.8,
        trailSize: 1
    )
}

struct DitherPalette {
    var background: Color
    var deepTeal: Color
    var darkCyan: Color
    var deepBlue: Color
    var mutedBlue: Color
    var accentBlue: Color
    var accentCyan: Color

    static let `default` = DitherPalette(
        background: Color(red: 5.0 / 255.0, green: 6.0 / 255.0, blue: 12.0 / 255.0),
        deepTeal: Color(red: 0.006, green: 0.045, blue: 0.065),
        darkCyan: Color(red: 0.008, green: 0.095, blue: 0.135),
        deepBlue: Color(red: 0.012, green: 0.040, blue: 0.155),
        mutedBlue: Color(red: 0.025, green: 0.085, blue: 0.240),
        accentBlue: Color(red: 56.0 / 255.0, green: 79.0 / 255.0, blue: 1),
        accentCyan: Color(red: 46.0 / 255.0, green: 224.0 / 255.0, blue: 250.0 / 255.0)
    )
}
