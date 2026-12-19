import AVFoundation
import Combine
import MediaPlayer

@MainActor
final class PlayerManager: ObservableObject {
    @Published private(set) var station: Station?
    @Published private(set) var isPlaying = false
    @Published var volume: Float = 0.5 { didSet { player.volume = volume } }
    @Published var message: String?

    private let player = AVPlayer()
    private var bag = Set<AnyCancellable>()
    private var itemBag = Set<AnyCancellable>()
    private var retries = 0
    private var startedAt = Date()

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        player.volume = volume
        player.publisher(for: \.timeControlStatus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] s in self?.isPlaying = (s != .paused); self?.updateNowPlaying() }
            .store(in: &bag)
        let c = MPRemoteCommandCenter.shared()
        c.playCommand.addTarget { [weak self] _ in self?.player.play(); return .success }
        c.pauseCommand.addTarget { [weak self] _ in self?.player.pause(); return .success }
        c.togglePlayPauseCommand.addTarget { [weak self] _ in self?.togglePause(); return .success }
    }

    func play(station: Station) {
        self.station = station
        retries = 0
        startStream(station.url)
    }

    func togglePause() { isPlaying ? player.pause() : player.play() }

    func stop() {
        station = nil
        itemBag.removeAll()
        player.pause()
        player.replaceCurrentItem(with: nil)
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    private func startStream(_ url: URL) {
        itemBag.removeAll()
        let item = AVPlayerItem(url: url)
        let nc = NotificationCenter.default
        nc.publisher(for: .AVPlayerItemDidPlayToEndTime, object: item)
            .sink { [weak self] _ in Task { @MainActor in self?.reconnect() } }
            .store(in: &itemBag)
        nc.publisher(for: .AVPlayerItemFailedToPlayToEndTime, object: item)
            .sink { [weak self] _ in Task { @MainActor in self?.reconnect() } }
            .store(in: &itemBag)
        item.publisher(for: \.status)
            .sink { [weak self] s in if s == .failed { Task { @MainActor in self?.reconnect() } } }
            .store(in: &itemBag)
        player.replaceCurrentItem(with: item)
        player.volume = volume
        player.play()
        startedAt = Date()
        updateNowPlaying()
    }

    private func reconnect() {
        guard let station else { return }
        if Date().timeIntervalSince(startedAt) > 30 { retries = 0 }
        if retries >= 5 {
            message = "Le flux radio est coupé et ne repart pas. Relance une station."
            stop(); return
        }
        retries += 1
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if self.station == station { startStream(station.url) }
        }
    }

    private func updateNowPlaying() {
        guard let station else { return }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: station.display,
            MPMediaItemPropertyArtist: "Radio en direct",
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]
    }
}
