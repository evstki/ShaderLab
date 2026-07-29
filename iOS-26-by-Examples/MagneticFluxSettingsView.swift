import SwiftUI

struct MagneticFluxSettingsView: View {
    @Binding var configuration: MagneticFluxConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Field") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Strength",
                        value: $configuration.fieldStrength,
                        range: 0.25...2.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Pole Orbit",
                        value: $configuration.orbitRadius,
                        range: 0.12...0.7,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "Contour Glow",
                        value: $configuration.contourGlow,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Glyphs") {
                    ShaderSliderRow(
                        title: "Cell Size",
                        value: $configuration.cellSize,
                        range: 8...30,
                        step: 1,
                        digits: 0,
                        suffix: " pt"
                    )
                    ShaderSliderRow(
                        title: "Length",
                        value: $configuration.glyphLength,
                        range: 0.15...0.48,
                        step: 0.01
                    )
                    ShaderSliderRow(
                        title: "Thickness",
                        value: $configuration.thickness,
                        range: 0.015...0.14,
                        step: 0.005,
                        digits: 3
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "North",
                        selection: $configuration.northColor,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "South",
                        selection: $configuration.southColor,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Magnetic Flux Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
