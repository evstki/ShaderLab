import SwiftUI

struct SupershapeSettingsView: View {
    @Binding var configuration: SupershapeConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Superformula") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Symmetry",
                        value: $configuration.symmetry,
                        range: 2...16,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "N1",
                        value: $configuration.n1,
                        range: 0.08...2.5,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "N2",
                        value: $configuration.n2,
                        range: 0.08...3.0,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "N3",
                        value: $configuration.n3,
                        range: 0.08...3.0,
                        step: 0.02
                    )
                }

                Section("Contours") {
                    ShaderSliderRow(
                        title: "Layers",
                        value: $configuration.layers,
                        range: 2...8,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Line Width",
                        value: $configuration.lineWidth,
                        range: 0.008...0.09,
                        step: 0.002,
                        digits: 3
                    )
                    ShaderSliderRow(
                        title: "Twist",
                        value: $configuration.twist,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Radius",
                        value: $configuration.radius,
                        range: 0.4...1.1,
                        step: 0.02
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Inner", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Middle", selection: $configuration.colorB, supportsOpacity: false)
                    ColorPicker("Outer", selection: $configuration.colorC, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Supershape Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
