import SwiftUI

@main
struct SpeedLimitOverlayApp: App {
    @StateObject private var pip = PiPNumberController()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(pip)
                .preferredColorScheme(.dark)
        }
    }
}
