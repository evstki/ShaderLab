import SwiftUI

struct ShaderSliderRow: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    var digits = 2
    var scale = 1.0
    var suffix = ""

    var body: some View {
        VStack(spacing: 8) {
            LabeledContent(title) {
                Text(
                    "\(value * scale, format: .number.precision(.fractionLength(digits)))\(suffix)"
                )
                .foregroundStyle(.secondary)
                .monospacedDigit()
            }

            Slider(value: $value, in: range, step: step)
                .accessibilityLabel(title)
                .accessibilityValue(
                    Text(
                        "\(value * scale, format: .number.precision(.fractionLength(digits)))\(suffix)"
                    )
                )
        }
    }
}
