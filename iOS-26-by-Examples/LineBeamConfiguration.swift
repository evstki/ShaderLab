import BorderBeamKit

struct LineBeamConfiguration {
    var colorVariant: BeamColorVariant
    var duration: Double
    var cornerRadiusOffset: Double
    var brightness: Double
    var saturation: Double
    var hueRange: Double
    var strength: Double
    var staticColors: Bool
    var isActive: Bool

    static let `default` = LineBeamConfiguration(
        colorVariant: .colorful,
        duration: 3.1,
        cornerRadiusOffset: 0,
        brightness: 1.3,
        saturation: 1.2,
        hueRange: 13,
        strength: 1,
        staticColors: false,
        isActive: true
    )
}
