import SwiftUI

struct WaveSettingsView: View {
    @Binding var configuration: WaveConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Colors") {
                    ColorPicker(
                        "Top Leading",
                        selection: $configuration.palette.topLeading,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Top Trailing",
                        selection: $configuration.palette.topTrailing,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Bottom Leading",
                        selection: $configuration.palette.bottomLeading,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Bottom Trailing",
                        selection: $configuration.palette.bottomTrailing,
                        supportsOpacity: false
                    )
                }

                Section("Motion") {
                    valueRow("Speed", value: configuration.speed)
                    Slider(value: $configuration.speed, in: 0...2, step: 0.05)
                        .accessibilityLabel("Speed")

                    valueRow("Wave Strength", value: configuration.strength)
                    Slider(value: $configuration.strength, in: 0...1, step: 0.02)
                        .accessibilityLabel("Wave Strength")

                    valueRow("Softness", value: configuration.softness)
                    Slider(value: $configuration.softness, in: 0...1, step: 0.02)
                        .accessibilityLabel("Softness")
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Wave Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func valueRow(_ title: LocalizedStringKey, value: Double) -> some View {
        LabeledContent(title) {
            Text(value, format: .number.precision(.fractionLength(2)))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}
