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
        VStack(alignment: .center, spacing: 0) {
            Spacer(minLength: 180)

            Text("Find Your\nNext Adventure")
                .font(.custom("Satoshi-Bold", size: 48, relativeTo: .largeTitle))
                .tracking(-1.6)
                .lineSpacing(-3)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.72)
                .lineLimit(2)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 16)

            Text("Curated escapes and hidden places, chosen for your next unforgettable trip.")
                .font(.custom("Satoshi-Regular", size: 17, relativeTo: .body))
                .multilineTextAlignment(.center)
                .foregroundStyle(style.foreground.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 330)
                .padding(.bottom, 32)

            Button {
            } label: {
                Text("Start Exploring")
                    .font(.custom("Satoshi-Bold", size: 17, relativeTo: .headline))
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 62)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(style.buttonBackground)
            .foregroundStyle(style.buttonForeground)
            .padding(.bottom, 18)

            HStack(spacing: 4) {
                Text("Already planning with us?")
                    .foregroundStyle(style.foreground.opacity(0.65))

                Button("Sign in") {
                }
                .buttonStyle(.plain)
                .font(.custom("Satoshi-Medium", size: 15, relativeTo: .subheadline))
                .foregroundStyle(style.foreground)
            }
            .font(.custom("Satoshi-Regular", size: 15, relativeTo: .subheadline))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(style.foreground)
        .padding(.horizontal, 28)
        .padding(.bottom, 52)
        .accessibilityElement(children: .contain)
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
