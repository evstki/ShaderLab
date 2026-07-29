import SwiftUI

struct GlassOrbitSettingsView: View {
    @Binding var configuration: GlassOrbitConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Geometry") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Ring Radius",
                        value: $configuration.ringRadius,
                        range: 0.55...1.15,
                        step: 0.01
                    )
                    ShaderSliderRow(
                        title: "Tube Radius",
                        value: $configuration.tubeRadius,
                        range: 0.12...0.42,
                        step: 0.01
                    )
                    ShaderSliderRow(
                        title: "Surface Ripple",
                        value: $configuration.distortion,
                        range: 0...0.24,
                        step: 0.01
                    )
                    ShaderSliderRow(
                        title: "Glow",
                        value: $configuration.glow,
                        range: 0...2,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Glass",
                        selection: $configuration.glassColor,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Highlight",
                        selection: $configuration.highlightColor,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Glass Orbit Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
