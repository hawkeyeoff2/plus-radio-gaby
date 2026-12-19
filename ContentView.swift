import SwiftUI

struct ContentView: View {
    @EnvironmentObject var player: PlayerManager

    var body: some View {
        RadioView()
            .safeAreaInset(edge: .bottom, spacing: 0) { MiniPlayer() }
            .alert("Oups", isPresented: Binding(get: { player.message != nil }, set: { if !$0 { player.message = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(player.message ?? "") }
    }
}

struct MiniPlayer: View {
    @EnvironmentObject var player: PlayerManager

    var body: some View {
        if let s = player.station {
            HStack(spacing: 12) {
                Text(s.emoji).font(.title2)
                VStack(alignment: .leading) {
                    Text(s.display).font(.subheadline.bold()).lineLimit(1)
                    Text("En direct").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button { player.togglePause() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.title3)
                }
                Button { player.stop() } label: { Image(systemName: "stop.fill").font(.title3) }
            }
            .padding(12)
            .background(.ultraThinMaterial)
        }
    }
}
