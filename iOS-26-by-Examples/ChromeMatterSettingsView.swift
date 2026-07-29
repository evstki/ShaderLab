import SwiftUI

struct ChromeMatterSettingsView: View {
    @Binding var configuration: ChromeMatterConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Sculpture") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Ray Steps",
                        value: $configuration.steps,
                        range: 20...60,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Twist",
                        value: $configuration.twist,
                        range: 0...4,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Camera Distance",
                        value: $configuration.cameraDistance,
                        range: 2.4...4.5,
                        step: 0.05
                    )
                }

                Section("Surface") {
                    ShaderSliderRow(
                        title: "Reflectivity",
                        value: $configuration.reflectivity,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Rim Glow",
                        value: $configuration.rimGlow,
                        range: 0...2,
                        step: 0.05
                    )
                }

                Section("Environment") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Reflection A",
                        selection: $configuration.reflectionA,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Reflection B",
                        selection: $configuration.reflectionB,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Chrome Matter Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
