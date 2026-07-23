import SwiftUI

enum HalftoneDotShape: Float, CaseIterable, Identifiable {
    case circle = 0
    case diamond = 1
    case square = 2

    var id: Self { self }

    var title: String {
        switch self {
        case .circle:
            "Circle"
        case .diamond:
            "Diamond"
        case .square:
            "Square"
        }
    }
}

struct ChromaticHalftoneConfiguration {
    var speed: Double
    var cellSize: Double
    var fieldScale: Double
    var contrast: Double
    var screenAngle: Double
    var chromaticSeparation: Double
    var dotSoftness: Double
    var glow: Double
    var dotShape: HalftoneDotShape
    var background: Color
    var colorA: Color
    var colorB: Color
    var colorC: Color

    static let `default` = ChromaticHalftoneConfiguration(
        speed: 0.7,
        cellSize: 14,
        fieldScale: 1,
        contrast: 1.25,
        screenAngle: 18,
        chromaticSeparation: 0.55,
        dotSoftness: 0.035,
        glow: 0.45,
        dotShape: .circle,
        background: Color(red: 0.006, green: 0.008, blue: 0.018),
        colorA: Color(red: 0.08, green: 0.94, blue: 1),
        colorB: Color(red: 1, green: 0.10, blue: 0.62),
        colorC: Color(red: 1, green: 0.78, blue: 0.10)
    )
}
