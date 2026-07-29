import SwiftUI

struct DitherSettingsView: View {
    @Binding var configuration: DitherConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Pattern") {
                    LabeledContent("Shape", value: "Wave")
                    LabeledContent("Dither Matrix", value: "4×4 Bayer")

                    slider(
                        "Dot Size",
                        value: $configuration.size,
                        in: 0.5...6,
                        step: 0.1,
                        digits: 1
                    )
                    slider(
                        "Speed",
                        value: $configuration.speed,
                        in: 0...2,
                        step: 0.01
                    )
                    slider(
                        "Scale",
                        value: $configuration.scale,
                        in: 0.4...2.4,
                        step: 0.05
                    )
                }

                Section("Transform") {
                    slider(
                        "Rotation",
                        value: $configuration.rotation,
                        in: 0...360,
                        step: 1,
                        digits: 0,
                        suffix: "°"
                    )
                    slider(
                        "Horizontal Offset",
                        value: $configuration.offsetX,
                        in: -1...1,
                        step: 0.01
                    )
                    slider(
                        "Vertical Offset",
                        value: $configuration.offsetY,
                        in: -1...1,
                        step: 0.01
                    )
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.colorBack,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Foreground",
                        selection: $configuration.colorFront,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Dither Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func slider(
        _ title: LocalizedStringKey,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double,
        digits: Int = 2,
        suffix: String = ""
    ) -> some View {
        VStack(spacing: 8) {
            LabeledContent(title) {
                Text(
                    "\(value.wrappedValue, format: .number.precision(.fractionLength(digits)))\(suffix)"
                )
                .foregroundStyle(.secondary)
                .monospacedDigit()
            }

            Slider(value: value, in: range, step: step)
                .accessibilityLabel(title)
                .accessibilityValue(
                    Text(
                        "\(value.wrappedValue, format: .number.precision(.fractionLength(digits)))\(suffix)"
                    )
                )
        }
    }
}
