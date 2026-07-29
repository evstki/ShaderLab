import SwiftUI

struct OilSlickSettingsView: View {
    @Binding var configuration: OilSlickConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Thin Film") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Scale",
                        value: $configuration.scale,
                        range: 1.5...8,
                        step: 0.1
                    )
                    ShaderSliderRow(
                        title: "Thickness",
                        value: $configuration.thickness,
                        range: 0.2...2.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Distortion",
                        value: $configuration.distortion,
                        range: 0...1.8,
                        step: 0.05
                    )
                }

                Section("Surface") {
                    ShaderSliderRow(
                        title: "Ripple",
                        value: $configuration.ripple,
                        range: 0...1.6,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Gloss",
                        value: $configuration.gloss,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Base",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Cyan Band", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Magenta Band", selection: $configuration.colorB, supportsOpacity: false)
                    ColorPicker("Gold Band", selection: $configuration.colorC, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Oil Slick Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
