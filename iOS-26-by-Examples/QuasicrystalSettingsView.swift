import SwiftUI

struct QuasicrystalSettingsView: View {
    @Binding var configuration: QuasicrystalConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Interference") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Scale",
                        value: $configuration.scale,
                        range: 3...14,
                        step: 0.2
                    )
                    ShaderSliderRow(
                        title: "Symmetry",
                        value: $configuration.symmetry,
                        range: 4...12,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Contrast",
                        value: $configuration.contrast,
                        range: 0.4...2.4,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Glow",
                        value: $configuration.glow,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Phase Field") {
                    ShaderSliderRow(
                        title: "Warp",
                        value: $configuration.warp,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Vortex",
                        value: $configuration.vortex,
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
                    ColorPicker("Wave A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Wave B", selection: $configuration.colorB, supportsOpacity: false)
                    ColorPicker("Wave C", selection: $configuration.colorC, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Quasicrystal Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
