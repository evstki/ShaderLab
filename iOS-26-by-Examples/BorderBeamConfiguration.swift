import BorderBeamKit

struct BorderBeamConfiguration {
    var size: BeamSize
    var colorVariant: BeamColorVariant
    var duration: Double
    var borderRadius: Double
    var brightness: Double
    var saturation: Double
    var hueRange: Double
    var strength: Double
    var splashCount: Int
    var glowBlur: Double
    var staticColors: Bool
    var isActive: Bool

    static let `default` = BorderBeamConfiguration(
        size: .md,
        colorVariant: .colorful,
        duration: 2.8,
        borderRadius: 55,
        brightness: 1.7,
        saturation: 1.55,
        hueRange: 36,
        strength: 1,
        splashCount: 8,
        glowBlur: 16,
        staticColors: false,
        isActive: true
    )
}
