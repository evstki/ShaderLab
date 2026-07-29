import SwiftUI

struct CellularTidesSettingsView: View {
    @Binding var configuration: CellularTidesConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Cells") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Cell Scale",
                        value: $configuration.cellScale,
                        range: 2.5...10,
                        step: 0.1,
                        digits: 1
                    )
                    ShaderSliderRow(
                        title: "Border Width",
                        value: $configuration.borderWidth,
                        range: 0.01...0.14,
                        step: 0.005,
                        digits: 3
                    )
                    ShaderSliderRow(
                        title: "Touch Lens",
                        value: $configuration.lensStrength,
                        range: 0...0.8,
                        step: 0.02
                    )
                    ShaderSliderRow(
                        title: "Edge Glow",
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
                    ColorPicker("Cell A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Cell B", selection: $configuration.colorB, supportsOpacity: false)
                    ColorPicker(
                        "Cell Borders",
                        selection: $configuration.edgeColor,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Cellular Tides Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
