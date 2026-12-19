import SwiftUI

@main
struct RadioFRApp: App {
    @StateObject private var player = PlayerManager()
    @StateObject private var radios = RadioStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
                .environmentObject(radios)
                .task { await radios.loadLoop() }
        }
    }
}
