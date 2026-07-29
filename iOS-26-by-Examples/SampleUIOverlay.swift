import SwiftUI

enum SampleUIPreference {
    static let key = "showsSampleUI"
}

enum SampleUIStyle {
    case standard
    case inverted

    var foreground: Color {
        switch self {
        case .standard: .white
        case .inverted: .black
        }
    }

    var buttonBackground: Color {
        switch self {
        case .standard: .white
        case .inverted: .black
        }
    }

    var buttonForeground: Color {
        switch self {
        case .standard: .black
        case .inverted: .white
        }
    }
}

struct SampleUISettingsSection: View {
    @AppStorage(SampleUIPreference.key) private var showsSampleUI = false

    var body: some View {
        Section("Preview") {
            Toggle(isOn: $showsSampleUI) {
                Label("Sample UI", systemImage: "rectangle.on.rectangle")
            }

            Text("Adds a travel onboarding interface above every shader.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

struct SampleUIOverlay: View {
    var style: SampleUIStyle = .standard

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 180)

            Text("Hello, Maya")
                .font(.headline)
                .padding(.bottom, 14)

            Text("Find Your\nNext Adventure")
                .font(.system(size: 48, weight: .regular, design: .serif))
                .tracking(-1.2)
                .lineSpacing(-4)
                .minimumScaleFactor(0.72)
                .lineLimit(2)
                .padding(.bottom, 24)

            pageIndicator
                .padding(.bottom, 32)

            Button {
            } label: {
                Text("Start Exploring")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(style.buttonBackground)
            .foregroundStyle(style.buttonForeground)
            .padding(.bottom, 18)

            HStack(spacing: 4) {
                Text("Already planning with us?")
                    .foregroundStyle(style.foreground.opacity(0.65))

                Button("Sign in") {
                }
                .buttonStyle(.plain)
                .fontWeight(.semibold)
                .foregroundStyle(style.foreground)
            }
            .font(.subheadline)
        }
        .foregroundStyle(style.foreground)
        .padding(.horizontal, 28)
        .padding(.bottom, 52)
        .accessibilityElement(children: .contain)
    }

    private var pageIndicator: some View {
        HStack(spacing: 6) {
            Capsule()
                .frame(width: 44, height: 5)

            Capsule()
                .fill(style.foreground.opacity(0.46))
                .frame(width: 24, height: 5)

            Capsule()
                .fill(style.foreground.opacity(0.46))
                .frame(width: 24, height: 5)
        }
        .accessibilityHidden(true)
    }
}

private struct SampleUIOverlayModifier: ViewModifier {
    @AppStorage(SampleUIPreference.key) private var showsSampleUI = false
    let style: SampleUIStyle

    func body(content: Content) -> some View {
        content
            .overlay {
                if showsSampleUI {
                    SampleUIOverlay(style: style)
                }
            }
    }
}

extension View {
    func sampleUIOverlay(style: SampleUIStyle = .standard) -> some View {
        modifier(SampleUIOverlayModifier(style: style))
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [.indigo, .orange, .cyan],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        SampleUIOverlay()
    }
    .ignoresSafeArea()
}
