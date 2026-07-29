import SwiftUI

struct JuliaBloomSettingsView: View {
    @Binding var configuration: JuliaBloomConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Fractal") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "Zoom",
                        value: $configuration.zoom,
                        range: 0.6...3.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Iterations",
                        value: $configuration.iterations,
                        range: 20...64,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Rotation",
                        value: $configuration.rotation,
                        range: -0.8...0.8,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "Orbit Glow",
                        value: $configuration.glow,
                        range: 0...2.5,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Bloom A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Bloom B", selection: $configuration.colorB, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Julia Bloom Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
