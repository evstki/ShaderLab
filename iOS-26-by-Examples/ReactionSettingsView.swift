import SwiftUI

struct ReactionSettingsView: View {
    @Binding var configuration: ReactionConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                Section("Chemistry") {
                    ShaderSliderRow(
                        title: "Feed",
                        value: $configuration.feed,
                        range: 0.01...0.08,
                        step: 0.0005,
                        digits: 4
                    )
                    ShaderSliderRow(
                        title: "Kill",
                        value: $configuration.kill,
                        range: 0.04...0.075,
                        step: 0.0005,
                        digits: 4
                    )
                    ShaderSliderRow(
                        title: "Diffusion A",
                        value: $configuration.diffusionA,
                        range: 0.5...1.2,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Diffusion B",
                        value: $configuration.diffusionB,
                        range: 0.2...0.8,
                        step: 0.02
                    )
                }

                Section("Simulation") {
                    ShaderSliderRow(
                        title: "Time Step",
                        value: $configuration.timeStep,
                        range: 0.25...1.4,
                        step: 0.05
                    )
                    ShaderSliderRow(
                        title: "Steps per Frame",
                        value: $configuration.stepsPerFrame,
                        range: 1...12,
                        step: 1,
                        digits: 0
                    )
                    ShaderSliderRow(
                        title: "Brush Size",
                        value: $configuration.brushSize,
                        range: 0.008...0.09,
                        step: 0.002,
                        digits: 3
                    )
                    ShaderSliderRow(
                        title: "Contrast",
                        value: $configuration.contrast,
                        range: 0.5...2.5,
                        step: 0.05
                    )

                    Button("Restart Pattern", systemImage: "sparkles") {
                        configuration.restartID &+= 1
                    }
                }

                Section("Palette") {
                    ColorPicker(
                        "Background",
                        selection: $configuration.background,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Low Concentration",
                        selection: $configuration.lowColor,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "High Concentration",
                        selection: $configuration.highColor,
                        supportsOpacity: false
                    )
                    ColorPicker(
                        "Edge Accent",
                        selection: $configuration.accentColor,
                        supportsOpacity: false
                    )
                }

                Section {
                    Button("Reset to Default", systemImage: "arrow.counterclockwise") {
                        let nextRestartID = configuration.restartID &+ 1
                        configuration = .default
                        configuration.restartID = nextRestartID
                    }
                }
            }
            .navigationTitle("Reaction Garden Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
