import SwiftUI

enum SampleUIPreference {
    static let key = "showsSampleUI"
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
            .tint(.white)
            .foregroundStyle(.black)
            .padding(.bottom, 18)

            HStack(spacing: 4) {
                Text("Already planning with us?")
                    .foregroundStyle(.white.opacity(0.65))

                Button("Sign in") {
                }
                .buttonStyle(.plain)
                .fontWeight(.semibold)
            }
            .font(.subheadline)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 28)
        .padding(.bottom, 52)
        .background(alignment: .bottom) {
            LinearGradient(
                colors: [
                    .clear,
                    .black.opacity(0.12),
                    .black.opacity(0.68),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 520)
            .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
    }

    private var pageIndicator: some View {
        HStack(spacing: 6) {
            Capsule()
                .frame(width: 44, height: 5)

            Capsule()
                .fill(.white.opacity(0.46))
                .frame(width: 24, height: 5)

            Capsule()
                .fill(.white.opacity(0.46))
                .frame(width: 24, height: 5)
        }
        .accessibilityHidden(true)
    }
}

private struct SampleUIOverlayModifier: ViewModifier {
    @AppStorage(SampleUIPreference.key) private var showsSampleUI = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if showsSampleUI {
                    SampleUIOverlay()
                }
            }
    }
}

extension View {
    func sampleUIOverlay() -> some View {
        modifier(SampleUIOverlayModifier())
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
