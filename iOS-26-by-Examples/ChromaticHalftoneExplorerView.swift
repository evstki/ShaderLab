import SwiftUI

struct ChromaticHalftoneExplorerView: View {
    @State private var configuration = ChromaticHalftoneConfiguration.default
    @State private var presentedSheet: SheetDestination?

    var body: some View {
        ChromaticHalftoneShaderView(configuration: configuration)
            .ignoresSafeArea()
            .navigationTitle("Chromatic Halftone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Adjust shader", systemImage: "slider.horizontal.3") {
                        presentedSheet = .settings
                    }
                }
            }
            .sheet(item: $presentedSheet) { destination in
                switch destination {
                case .settings:
                    ChromaticHalftoneSettingsView(configuration: $configuration)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
            }
    }
}

private enum SheetDestination: String, Identifiable {
    case settings

    var id: String { rawValue }
}

#Preview {
    NavigationStack {
        ChromaticHalftoneExplorerView()
    }
}
