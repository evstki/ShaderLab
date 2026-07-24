import SwiftUI

struct NeonFoldExplorerView: View {
    @State private var configuration = NeonFoldConfiguration.default
    @State private var presentedSheet: SheetDestination?

    var body: some View {
        NeonFoldShaderView(configuration: configuration)
            .ignoresSafeArea()
            .navigationTitle("Neon Fold")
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
                    NeonFoldSettingsView(configuration: $configuration)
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
        NeonFoldExplorerView()
    }
}
