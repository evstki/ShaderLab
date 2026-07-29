import SwiftUI

struct MoireLensSettingsView: View {
    @Binding var configuration: MoireLensConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Screens") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Frequency",
                        value: $configuration.frequency,
                        range: 8...50,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Angle Gap",
                        value: $configuration.angleGap,
                        range: 1...30,
                        step: 1,
                        digits: 0,
                        suffix: "°"
                    )
                    ShaderSliderRow(
                        title: "Line Width",
                        value: $configuration.lineWidth,
                        range: 0.02...0.35,
                        step: 0.01
                    )
                    ShaderSliderRow(
                        title: "Drift",
                        value: $configuration.drift,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Lens") {
                    ShaderSliderRow(
                        title: "Radius",
                        value: $configuration.lensRadius,
                        range: 0.12...0.9,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "Strength",
                        value: $configuration.lensStrength,
                        range: 0...1.8,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Screen A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Screen B", selection: $configuration.colorB, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Moiré Lens Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
