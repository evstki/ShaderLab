import BorderBeamKit
import SwiftUI

struct LineBeamSettingsView: View {
    @Binding var configuration: LineBeamConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Source") {
                    Text("Uses the original Line palette, 3.1-second travel, breathe and spike keyframes, and 8-point bloom—remapped around the screen perimeter.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Line") {
                    Picker("Palette", selection: $configuration.colorVariant) {
                        Text("Colorful").tag(BeamColorVariant.colorful)
                        Text("Ocean").tag(BeamColorVariant.ocean)
                        Text("Sunset").tag(BeamColorVariant.sunset)
                        Text("Mono").tag(BeamColorVariant.mono)
                    }

                    Toggle("Animation", isOn: $configuration.isActive)
                    Toggle("Static Colors", isOn: $configuration.staticColors)
                }

                Section("Motion") {
                    ShaderSliderRow(
                        title: "Loop Duration",
                        value: $configuration.duration,
                        range: 1.2...8,
                        step: 0.1,
                        digits: 1,
                        suffix: " s"
                    )
                    ShaderSliderRow(
                        title: "Hue Sweep",
                        value: $configuration.hueRange,
                        range: 0...13,
                        step: 1,
                        digits: 0,
                        suffix: "°"
                    )
                    .disabled(configuration.staticColors)

                    Text("The original Line renderer caps hue animation at 13°.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Appearance") {
                    ShaderSliderRow(
                        title: "Intensity",
                        value: $configuration.strength,
                        range: 0.1...1,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Brightness",
                        value: $configuration.brightness,
                        range: 0.6...2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Saturation",
                        value: $configuration.saturation,
                        range: 0.5...2.2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Corner Offset",
                        value: $configuration.cornerRadiusOffset,
                        range: -24...24,
                        step: 1,
                        digits: 0,
                        suffix: " pt"
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        configuration = .default
                    }
                }
            }
            .navigationTitle("Line Beam Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
