import SwiftUI

struct EventHorizonSettingsView: View {
    @Binding var configuration: EventHorizonConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Spacetime") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Gravity",
                        value: $configuration.gravity,
                        range: 0.1...1.8,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Horizon",
                        value: $configuration.horizonRadius,
                        range: 0.08...0.34,
                        step: 0.01
                    )
                    ShaderSliderRow(
                        title: "Stars",
                        value: $configuration.starDensity,
                        range: 12...48,
                        step: 1,
                        digits: 0
                    )
                }

                Section("Accretion Disk") {
                    ShaderSliderRow(
                        title: "Radius",
                        value: $configuration.diskRadius,
                        range: 0.35...1.0,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "Tilt",
                        value: $configuration.diskTilt,
                        range: 8...48,
                        step: 1,
                        digits: 0,
                        suffix: "°"
                    )
                    ShaderSliderRow(
                        title: "Flare",
                        value: $configuration.flare,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Space",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Hot Edge", selection: $configuration.hotColor, supportsOpacity: false)
                    ColorPicker("Blue Shift", selection: $configuration.coolColor, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Event Horizon Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
