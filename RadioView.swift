import SwiftUI

struct RadioView: View {
    @EnvironmentObject var radios: RadioStore
    @EnvironmentObject var player: PlayerManager
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                if radios.loading && radios.featured.isEmpty { ProgressView("Chargement des radios…") }
                if let e = radios.error, radios.featured.isEmpty { Text(e).foregroundStyle(.red) }

                if query.isEmpty {
                    Section("Sélection") { ForEach(radios.featured) { row($0) } }
                    Section("Toutes les radios") { ForEach(radios.others.prefix(300)) { row($0) } }
                } else {
                    ForEach(radios.search(query)) { row($0) }
                }

                Section("Volume") {
                    HStack {
                        Image(systemName: "speaker.fill")
                        Slider(value: $player.volume, in: 0...1)
                        Image(systemName: "speaker.wave.3.fill")
                    }
                }
            }
            .searchable(text: $query, prompt: "Rechercher une radio")
            .navigationTitle("Radios 🇫🇷")
        }
    }

    private func row(_ s: Station) -> some View {
        Button { player.play(station: s) } label: {
            HStack {
                Text(s.emoji).font(.title2)
                VStack(alignment: .leading) {
                    Text(s.display).foregroundStyle(.primary)
                    if !s.desc.isEmpty { Text(s.desc).font(.caption).foregroundStyle(.secondary) }
                }
                Spacer()
                if player.station?.id == s.id { Image(systemName: "waveform").foregroundStyle(.tint) }
            }
        }
    }
}
