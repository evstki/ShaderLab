import BorderBeamKit

struct BorderBeamConfiguration {
    var usesPackageDefaults: Bool
    var size: BeamSize
    var colorVariant: BeamColorVariant
    var duration: Double
    var cornerRadiusOffset: Double
    var brightness: Double
    var saturation: Double
    var hueRange: Double
    var strength: Double
    var staticColors: Bool
    var isActive: Bool

    static let `default` = BorderBeamConfiguration(
        usesPackageDefaults: true,
        size: .md,
        colorVariant: .colorful,
        duration: 1.96,
        cornerRadiusOffset: 0,
        brightness: 1.3,
        saturation: 1.2,
        hueRange: 30,
        strength: 1,
        staticColors: false,
        isActive: true
    )
}
