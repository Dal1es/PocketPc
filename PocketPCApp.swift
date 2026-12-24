import SwiftUI

@main
struct PocketPCApp: App {
    var body: some Scene {
        WindowGroup {
            DesktopView()
                .preferredColorScheme(.dark)
        }
    }
}
