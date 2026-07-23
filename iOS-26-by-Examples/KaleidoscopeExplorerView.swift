import SwiftUI

struct KaleidoscopeExplorerView: View {
    @State private var configuration = KaleidoscopeConfiguration.default
    @State private var presentedSheet: SheetDestination?

    var body: some View {
        KaleidoscopeShaderView(configuration: configuration)
            .ignoresSafeArea()
            .navigationTitle("Kaleidoscope")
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
                    KaleidoscopeSettingsView(configuration: $configuration)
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
        KaleidoscopeExplorerView()
    }
}
