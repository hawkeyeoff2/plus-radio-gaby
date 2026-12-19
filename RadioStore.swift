import Foundation

private struct RBStation: Decodable {
    let stationuuid: String?
    let name: String?
    let url: String?
    let url_resolved: String?
    let tags: String?
}

@MainActor
final class RadioStore: ObservableObject {
    @Published var featured: [Station] = []
    @Published var others: [Station] = []
    @Published var loading = false
    @Published var error: String?

    private let hosts = [
        "https://de1.api.radio-browser.info", "https://de2.api.radio-browser.info",
        "https://fr1.api.radio-browser.info", "https://nl1.api.radio-browser.info",
        "https://at1.api.radio-browser.info",
    ]

    func loadLoop() async {
        while !Task.isCancelled {
            var ok = false
            for _ in 1...5 {
                if await refresh() { ok = true; break }
                try? await Task.sleep(nanoseconds: 15_000_000_000)
            }
            try? await Task.sleep(nanoseconds: (ok ? 12 * 3600 : 300) * 1_000_000_000)
        }
    }

    func refresh() async -> Bool {
        loading = true
        defer { loading = false }
        var data: [RBStation]?
        for host in hosts {
            var comps = URLComponents(string: "\(host)/json/stations/bycountrycodeexact/FR")!
            comps.queryItems = [
                .init(name: "hidebroken", value: "true"), .init(name: "order", value: "votes"),
                .init(name: "reverse", value: "true"), .init(name: "limit", value: "5000"),
            ]
            var req = URLRequest(url: comps.url!, timeoutInterval: 45)
            req.setValue("RadioFR-iOS/1.0", forHTTPHeaderField: "User-Agent")
            do {
                let (d, _) = try await URLSession.shared.data(for: req)
                data = try JSONDecoder().decode([RBStation].self, from: d)
                break
            } catch { print("[radio-browser] \(host) KO: \(error)") }
        }
        guard let data else { error = "Impossible de charger les radios."; return false }

        var byName: [String: Station] = [:]
        var ordered: [String] = []
        for s in data {
            let name = (s.name ?? "").trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty, let u = s.url_resolved ?? s.url, let url = URL(string: u) else { continue }
            let key = norm(name)
            if byName[key] != nil { continue }
            let tags = (s.tags ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            byName[key] = Station(id: s.stationuuid ?? key, name: name, url: url, desc: tags.prefix(3).joined(separator: " • "))
            ordered.append(key)
        }

        var feat: [Station] = []
        for (label, emoji, desc, keys) in featuredList {
            var found = keys.compactMap { byName[$0] }.first
            if found == nil {
                found = ordered.first(where: { k in keys.contains { k.hasPrefix($0) } }).flatMap { byName[$0] }
            }
            if let st = found, !feat.contains(where: { $0.id == st.id }) {
                feat.append(Station(id: st.id, name: st.name, url: st.url, desc: desc, emoji: emoji, label: label))
            }
        }
        let featIDs = Set(feat.map(\.id))
        featured = feat
        others = ordered.compactMap { byName[$0] }.filter { !featIDs.contains($0.id) }
        error = nil
        return true
    }

    func search(_ query: String) -> [Station] {
        let q = norm(query)
        let all = featured + others
        let starts = all.filter { norm($0.display).hasPrefix(q) }
        let contains = all.filter { norm($0.display).contains(q) && !norm($0.display).hasPrefix(q) }
        return Array((starts + contains).prefix(100))
    }
}
