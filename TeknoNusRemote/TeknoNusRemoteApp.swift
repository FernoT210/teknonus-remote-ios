import SwiftUI

@main
struct TeknoNusRemoteApp: App {
    @StateObject private var store = PcStore()

    var body: some Scene {
        WindowGroup {
            HomeView(store: store)
                .preferredColorScheme(.dark)
        }
    }
}