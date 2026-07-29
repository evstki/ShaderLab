import SwiftUI

struct ChromaticHalftoneSettingsView: View {
    @Binding var configuration: ChromaticHalftoneConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Field") {
                    ShaderSliderRow(
                        title: "Speed",
                        value: $configuration.speed,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Field Scale",
                        value: $configuration.fieldScale,
                        range: 0.55...2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Contrast",
                        value: $configuration.contrast,
                        range: 0.5...2.5,
                        step: 0.05
                    )
                }

                Section("Halftone") {
                    Picker("Dot Shape", selection: $configuration.dotShape) {
                        ForEach(HalftoneDotShape.allCases) { shape in
                            Text(shape.title).tag(shape)
                        }
                    }
                    .pickerStyle(.segmented)

                    ShaderSliderRow(
                        title: "Cell Size",
                        value: $configuration.cellSize,
                        range: 6...28,
                        step: 1,
                        digits: 0,
                        suffix: " pt"
                    )
                    ShaderSliderRow(
                        title: "Screen Angle",
                        value: $configuration.screenAngle,
                        range: -45...45,
                        step: 1,
                        digits: 0,
                        suffix: "°"
                    )
                    ShaderSliderRow(
                        title: "Color Separation",
                        value: $configuration.chromaticSeparation,
                        range: 0...1.5,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Dot Softness",
                        value: $configuration.dotSoftness,
                        range: 0.005...0.12,
                        step: 0.005,
                        digits: 3
                    )
                    ShaderSliderRow(
                        title: "Glow",
                        value: $configuration.glow,
                        range: 0...1.5,
                        step: 0.05
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker("Ink A", selection: $configuration.colorA, supportsOpacity: false)
                    ColorPicker("Ink B", selection: $configuration.colorB, supportsOpacity: false)
                    ColorPicker("Ink C", selection: $configuration.colorC, supportsOpacity: false)
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Chromatic Halftone Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
