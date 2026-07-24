import SwiftUI

struct QuasicrystalExplorerView: View {
    @State private var configuration = QuasicrystalConfiguration.default
    @State private var presentedSheet: SheetDestination?

    var body: some View {
        QuasicrystalShaderView(configuration: configuration)
            .ignoresSafeArea()
            .navigationTitle("Quasicrystal")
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
                    QuasicrystalSettingsView(configuration: $configuration)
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
        QuasicrystalExplorerView()
    }
}
