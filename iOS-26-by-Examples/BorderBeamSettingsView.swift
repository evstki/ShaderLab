import BorderBeamKit
import SwiftUI

struct BorderBeamSettingsView: View {
    @Binding var configuration: BorderBeamConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Beam") {
                    Picker("Style", selection: $configuration.size) {
                        Text("Full").tag(BeamSize.md)
                        Text("Compact").tag(BeamSize.sm)
                        Text("Line").tag(BeamSize.line)
                    }
                    .pickerStyle(.segmented)

                    Picker("Palette", selection: $configuration.colorVariant) {
                        Text("Colorful").tag(BeamColorVariant.colorful)
                        Text("Ocean").tag(BeamColorVariant.ocean)
                        Text("Sunset").tag(BeamColorVariant.sunset)
                        Text("Mono").tag(BeamColorVariant.mono)
                    }

                    Picker("Splash Density", selection: $configuration.splashCount) {
                        Text("Low").tag(4)
                        Text("Medium").tag(6)
                        Text("High").tag(8)
                    }

                    Toggle("Animation", isOn: $configuration.isActive)
                    Toggle("Static Colors", isOn: $configuration.staticColors)
                }

                Section("Motion") {
                    ShaderSliderRow(
                        title: "Loop Duration",
                        value: $configuration.duration,
                        range: 0.8...8,
                        step: 0.1,
                        digits: 1,
                        suffix: " s"
                    )
                    ShaderSliderRow(
                        title: "Hue Sweep",
                        value: $configuration.hueRange,
                        range: 0...90,
                        step: 1,
                        digits: 0,
                        suffix: "°"
                    )
                    .disabled(configuration.staticColors)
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
                        title: "Glow Blur",
                        value: $configuration.glowBlur,
                        range: 2...20,
                        step: 0.5,
                        digits: 1,
                        suffix: " pt"
                    )
                    ShaderSliderRow(
                        title: "Screen Radius",
                        value: $configuration.borderRadius,
                        range: 32...72,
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
            .navigationTitle("Border Beam Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
