import SwiftUI

struct NeonFoldSettingsView: View {
    @Binding var configuration: NeonFoldConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Tunnel") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Layers",
                        value: $configuration.layers,
                        range: 4...12,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Folds",
                        value: $configuration.folds,
                        range: 3...12,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Rotation",
                        value: $configuration.rotation,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Light") {
                    ShaderSliderRow(
                        title: "Line Width",
                        value: $configuration.lineWidth,
                        range: 0.008...0.08,
                        step: 0.002,
                        digits: 3
                    )
                    ShaderSliderRow(
                        title: "Pulse",
                        value: $configuration.pulse,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Bloom",
                        value: $configuration.bloom,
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
                    ColorPicker("Near", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Far", selection: $configuration.colorB, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Neon Fold Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
