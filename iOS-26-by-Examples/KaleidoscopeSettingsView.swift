import SwiftUI

struct KaleidoscopeSettingsView: View {
    @Binding var configuration: KaleidoscopeConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Mirror") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Symmetry",
                        value: $configuration.symmetry,
                        range: 3...14,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Zoom",
                        value: $configuration.zoom,
                        range: 0.5...3,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Rotation",
                        value: $configuration.rotation,
                        range: -1...1,
                        step: 0.02
                    )
                }

                Section("Pattern") {
                    ShaderSliderRow(
                        title: "Detail",
                        value: $configuration.detail,
                        range: 3...24,
                        step: 0.5,
                        digits: 1
                    )
                    ShaderSliderRow(
                        title: "Edge Glow",
                        value: $configuration.edgeGlow,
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
                    ColorPicker("Facet A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Facet B", selection: $configuration.colorB, supportsOpacity: false)
                    ColorPicker("Facet C", selection: $configuration.colorC, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Kaleidoscope Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
