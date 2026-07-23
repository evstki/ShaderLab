import SwiftUI

struct ReactionConfiguration {
    var restartID: UInt32
    var feed: Double
    var kill: Double
    var diffusionA: Double
    var diffusionB: Double
    var timeStep: Double
    var stepsPerFrame: Double
    var brushSize: Double
    var contrast: Double
    var background: Color
    var lowColor: Color
    var highColor: Color
    var accentColor: Color

    static let `default` = ReactionConfiguration(
        restartID: 0,
        feed: 0.055,
        kill: 0.062,
        diffusionA: 1,
        diffusionB: 0.48,
        timeStep: 1,
        stepsPerFrame: 8,
        brushSize: 0.035,
        contrast: 1.2,
        background: Color(red: 0.018, green: 0.022, blue: 0.035),
        lowColor: Color(red: 0.035, green: 0.18, blue: 0.22),
        highColor: Color(red: 0.24, green: 0.94, blue: 0.72),
        accentColor: Color(red: 0.72, green: 1, blue: 0.94)
    )
}
