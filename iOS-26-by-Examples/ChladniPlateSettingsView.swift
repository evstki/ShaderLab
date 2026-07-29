import SwiftUI

struct ChladniPlateSettingsView: View {
    @Binding var configuration: ChladniPlateConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Resonance") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Mode A",
                        value: $configuration.modeA,
                        range: 1...8,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Mode B",
                        value: $configuration.modeB,
                        range: 2...10,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Vibration",
                        value: $configuration.vibration,
                        range: 0...1,
                        step: 0.02
                    )
                }

                Section("Material") {
                    ShaderSliderRow(
                        title: "Node Sharpness",
                        value: $configuration.sharpness,
                        range: 5...36,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Sand Grain",
                        value: $configuration.grain,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Plate",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Sand",
                        selection: $configuration.sandColor,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Node Glow",
                        selection: $configuration.glowColor,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Chladni Plate Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
