import Foundation

struct Station: Identifiable, Hashable {
    let id: String
    let name: String
    let url: URL
    var desc = ""
    var emoji = "📻"
    var label = ""
    var display: String { label.isEmpty ? name : label }
}

func norm(_ s: String) -> String {
    s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "fr"))
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

// (nom affiché, emoji, description, noms à chercher)
let featuredList: [(String, String, String, [String])] = [
    ("Sweet FM", "🍬", "Pop • Hits • Variétés", ["sweet fm"]),
    ("M Radio", "🎶", "Chanson française • Variétés", ["m radio"]),
    ("Nostalgie", "🕰️", "Oldies • Rétro • Classiques", ["nostalgie"]),
    ("Fun Radio", "🎵", "Dance • Club • Électro", ["fun radio"]),
    ("RTL", "📻", "Actualités • Talk • Variétés", ["rtl"]),
    ("RTL2", "🎸", "Rock • Pop Rock", ["rtl2", "rtl 2"]),
    ("Skyrock", "🎤", "Rap • Hip-Hop • R&B", ["skyrock"]),
    ("Voltage", "⚡", "Électro • Dance • Club", ["voltage"]),
    ("Contact FM", "🎙️", "Pop • Hits • Régionale", ["contact fm"]),
    ("Europe 2", "🎹", "Pop • Rock • Actuel", ["europe 2"]),
    ("Mouv'", "🎺", "Hip-Hop • R&B • Urbain", ["mouv'", "mouv"]),
    ("Rire & Chansons", "😂", "Humour • Comique", ["rire & chansons", "rire et chansons"]),
    ("Chérie FM", "💝", "Pop • Variétés • Love Songs", ["cherie fm"]),
    ("Radio Classique", "🎻", "Classique • Instrumental", ["radio classique"]),
    ("franceinfo", "📰", "Info en continu", ["franceinfo", "france info"]),
]
