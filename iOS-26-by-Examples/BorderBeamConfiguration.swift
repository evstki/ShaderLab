import BorderBeamKit

struct BorderBeamConfiguration {
    var size: BeamSize
    var colorVariant: BeamColorVariant
    var duration: Double
    var borderRadius: Double
    var cardWidthFraction: Double
    var cardAspectRatio: Double
    var brightness: Double
    var saturation: Double
    var hueRange: Double
    var strength: Double
    var staticColors: Bool
    var isActive: Bool

    static let `default` = BorderBeamConfiguration(
        size: .md,
        colorVariant: .colorful,
        duration: 2.8,
        borderRadius: 28,
        cardWidthFraction: 0.84,
        cardAspectRatio: 1.28,
        brightness: 1.4,
        saturation: 1.35,
        hueRange: 36,
        strength: 1,
        staticColors: false,
        isActive: true
    )
}
