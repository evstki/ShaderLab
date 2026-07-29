import SwiftUI

@main
struct ShaderLabApp: App {
    init() {
        SatoshiFonts.register()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
