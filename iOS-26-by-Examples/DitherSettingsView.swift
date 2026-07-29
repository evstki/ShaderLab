import SwiftUI

struct DitherSettingsView: View {
    @Binding var configuration: DitherConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                SampleUISettingsSection()

                fieldSection
                ditherSection
                interactionSection
                paletteSection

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

    private var fieldSection: some View {
        Section("Field") {
            slider("Speed", value: $configuration.speed, in: 0...2, step: 0.05)
            slider("Noise Scale", value: $configuration.noiseScale, in: 1.5...6, step: 0.05)
            slider("Warp Strength", value: $configuration.warpStrength, in: 0...2.5, step: 0.05)
            slider("Boundary Height", value: $configuration.boundaryHeight, in: 0.30...0.70, step: 0.01)
            slider("Boundary Roughness", value: $configuration.boundaryRoughness, in: 0...0.35, step: 0.01)
            slider("Edge Softness", value: $configuration.edgeSoftness, in: 0.35...2, step: 0.05)
        }
    }

    private var ditherSection: some View {
        Section("Dithering") {
            slider(
                "Cell Size",
                value: $configuration.ditherCellSize,
                in: 1...6,
                step: 1,
                digits: 0,
                suffix: " px"
            )
            slider("Threshold", value: $configuration.ditherThreshold, in: 0...0.40, step: 0.01)
            slider("Spread", value: $configuration.ditherSpread, in: 0.35...1.75, step: 0.05)
        }
    }

    private var interactionSection: some View {
        Section("Accents & Trail") {
            slider(
                "Ambient Accents",
                value: $configuration.accentDensity,
                in: 0...0.04,
                step: 0.0025,
                scale: 100,
                suffix: "%"
            )
            slider(
                "Trail Lifetime",
                value: $configuration.trailLifetime,
                in: 0.5...3,
                step: 0.1,
                digits: 1,
                suffix: " s"
            )
            slider(
                "Trail Size",
                value: $configuration.trailSize,
                in: 0.5...2.5,
                step: 0.1,
                digits: 1,
                suffix: "×"
            )
        }
    }

    private var paletteSection: some View {
        Section("Palette") {
            colorPicker("Background", selection: $configuration.palette.background)
            colorPicker("Deep Teal", selection: $configuration.palette.deepTeal)
            colorPicker("Dark Cyan", selection: $configuration.palette.darkCyan)
            colorPicker("Deep Blue", selection: $configuration.palette.deepBlue)
            colorPicker("Muted Blue", selection: $configuration.palette.mutedBlue)
            colorPicker("Accent Blue", selection: $configuration.palette.accentBlue)
            colorPicker("Accent Cyan", selection: $configuration.palette.accentCyan)
        }
    }

    private func colorPicker(_ title: LocalizedStringKey, selection: Binding<Color>) -> some View {
        ColorPicker(title, selection: selection, supportsOpacity: false)
    }

    private func slider(
        _ title: LocalizedStringKey,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double,
        digits: Int = 2,
        scale: Double = 1,
        suffix: String = ""
    ) -> some View {
        VStack(spacing: 8) {
            LabeledContent(title) {
                Text(
                    "\(value.wrappedValue * scale, format: .number.precision(.fractionLength(digits)))\(suffix)"
                )
                .foregroundStyle(.secondary)
                .monospacedDigit()
            }

            Slider(value: value, in: range, step: step)
                .accessibilityLabel(title)
                .accessibilityValue(
                    Text(
                        "\(value.wrappedValue * scale, format: .number.precision(.fractionLength(digits)))\(suffix)"
                    )
                )
        }
    }
}
