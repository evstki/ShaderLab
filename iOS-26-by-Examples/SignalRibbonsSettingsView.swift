import SwiftUI

struct SignalRibbonsSettingsView: View {
    @Binding var configuration: SignalRibbonsConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Motion") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Ribbons",
                        value: $configuration.ribbonCount,
                        range: 2...8,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Frequency",
                        value: $configuration.frequency,
                        range: 0.8...5,
                        step: 0.1,
                        digits: 1
                    )
                    ShaderSliderRow(
                        title: "Amplitude",
                        value: $configuration.amplitude,
                        range: 0.05...0.5,
                        step: 0.01
                    )
                }

                Section("Light") {
                    ShaderSliderRow(
                        title: "Thickness",
                        value: $configuration.thickness,
                        range: 0.003...0.035,
                        step: 0.001,
                        digits: 3
                    )
                    ShaderSliderRow(
                        title: "Bloom",
                        value: $configuration.bloom,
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
                    ColorPicker(
                        "Ribbon A",
                        selection: $configuration.colorA,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Ribbon B",
                        selection: $configuration.colorB,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Signal Ribbons Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
