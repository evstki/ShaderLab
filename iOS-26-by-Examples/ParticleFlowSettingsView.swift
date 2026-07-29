import SwiftUI

struct ParticleFlowSettingsView: View {
    @Binding var configuration: ParticleFlowConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Motion") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.8,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Turbulence",
                        value: $configuration.turbulence,
                        range: 0...2.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Touch Attraction",
                        value: $configuration.attraction,
                        range: -1.5...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Damping",
                        value: $configuration.damping,
                        range: 0.85...0.995,
                        step: 0.005,
                        digits: 3
                    )
                }

                Section("Particles") {
                    ShaderSliderRow(
                        title: "Count",
                        value: $configuration.particleCount,
                        range: 2_000...20_000,
                        step: 1_000,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Point Size",
                        value: $configuration.pointSize,
                        range: 1...6,
                        step: 0.1,
                        digits: 1,
                        suffix: " pt"
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Particles A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Particles B", selection: $configuration.colorB, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Particle Flow Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
