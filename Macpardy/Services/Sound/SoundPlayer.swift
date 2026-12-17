//
//  SoundPlayer.swift
//  Macpardy
//

import AVFoundation
import Foundation
import Observation
import OSLog

/// Plays the game's sound effects and background music through the host's Mac.
///
/// Effects and music have separate on/off switches; those, the chosen board and
/// Final soundtracks
/// and the music volume are remembered between launches. The host's own track is
/// copied into Application Support/Macpardy/Music, so no bookmark or new
/// entitlement is needed to play it on later launches.
/// A missing or unreadable sound file is logged and skipped; it never stops the game.
@Observable
final class SoundPlayer {

    static let shared = SoundPlayer()

    static let defaultMusicVolume = 0.25

    private enum Key {
        static let effects = "sound.effectsEnabled"
        static let music = "sound.musicEnabled"
        static let soundtrack = "sound.soundtrack"
        static let finalSoundtrack = "sound.finalSoundtrack"
        static let musicVolume = "sound.musicVolume"
    }

    var effectsEnabled: Bool {
        didSet {
            AppLogger.control.change("SoundPlayer.effectsEnabled", from: oldValue, to: effectsEnabled)
            defaults.set(effectsEnabled, forKey: Key.effects)
            if !effectsEnabled { stopEffects() }
        }
    }

    var musicEnabled: Bool {
        didSet {
            AppLogger.control.change("SoundPlayer.musicEnabled", from: oldValue, to: musicEnabled)
            defaults.set(musicEnabled, forKey: Key.music)
            syncMusic()
        }
    }

    /// The board music. Switching tracks while it plays switches it straight away.
    var soundtrack: Soundtrack {
        didSet {
            guard soundtrack != oldValue else { return }
            AppLogger.control.change("SoundPlayer.soundtrack", from: oldValue.rawValue, to: soundtrack.rawValue)
            defaults.set(soundtrack.rawValue, forKey: Key.soundtrack)
            syncMusic()
        }
    }

    /// The music while teams write their Final Macpardy answers.
    var finalSoundtrack: Soundtrack {
        didSet {
            guard finalSoundtrack != oldValue else { return }
            AppLogger.control.change("SoundPlayer.finalSoundtrack", from: oldValue.rawValue, to: finalSoundtrack.rawValue)
            defaults.set(finalSoundtrack.rawValue, forKey: Key.finalSoundtrack)
            syncMusic()
        }
    }

    /// 0...1. Not logged here, since a slider sets it on every tick: see `logMusicVolume()`.
    var musicVolume: Double {
        didSet {
            defaults.set(musicVolume, forKey: Key.musicVolume)
            musicPlayer?.volume = Float(musicVolume)
            previewPlayer?.volume = Float(musicVolume)
        }
    }

    /// The soundtrack being previewed from Settings, if any. The board music
    /// waits while a preview plays.
    private(set) var previewing: Soundtrack?

    /// The host's own track (`Soundtrack.custom`), if they added one.
    private(set) var customTrackURL: URL?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let bundle: Bundle
    @ObservationIgnored private let musicDirectory: URL?
    @ObservationIgnored private var players: [SoundEffect: AVAudioPlayer] = [:]
    @ObservationIgnored private var musicPlayer: AVAudioPlayer?
    /// The track `musicPlayer` holds.
    @ObservationIgnored private var musicTrack: Soundtrack?
    @ObservationIgnored private var previewPlayer: AVAudioPlayer?
    @ObservationIgnored private var wantedMusic: SoundCue.Music?

    /// - Parameter musicDirectory: Where the host's own track is kept. Defaults to
    ///   Application Support/Macpardy/Music; tests pass a temporary directory.
    init(defaults: UserDefaults = .standard, bundle: Bundle = .main, musicDirectory: URL? = nil) {
        self.defaults = defaults
        self.bundle = bundle
        let musicDirectory = musicDirectory ?? FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("Macpardy/Music", isDirectory: true)
        self.musicDirectory = musicDirectory
        let customTrackURL = musicDirectory.flatMap {
            try? FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil, options: .skipsHiddenFiles).first
        }
        self.customTrackURL = customTrackURL
        self.effectsEnabled = defaults.object(forKey: Key.effects) as? Bool ?? true
        self.musicEnabled = defaults.object(forKey: Key.music) as? Bool ?? true
        let stored = defaults.string(forKey: Key.soundtrack).flatMap(Soundtrack.init(rawValue:)) ?? .default
        let custom: [Soundtrack] = customTrackURL == nil ? [] : [.custom]
        self.soundtrack = (Soundtrack.board + custom).contains(stored) ? stored : .default
        let storedFinal = defaults.string(forKey: Key.finalSoundtrack).flatMap(Soundtrack.init(rawValue:))
        self.finalSoundtrack = storedFinal.flatMap { (Soundtrack.final + custom).contains($0) ? $0 : nil } ?? .defaultFinal
        self.musicVolume = min(max(defaults.object(forKey: Key.musicVolume) as? Double ?? Self.defaultMusicVolume, 0), 1)
    }

    /// Plays an effect, if effects are on, starting `offset` seconds in.
    func play(_ effect: SoundEffect, from offset: TimeInterval = 0) {
        guard effectsEnabled, let player = player(for: effect) else { return }
        player.currentTime = min(max(0, offset), player.duration)
        player.play()
        AppLogger.control.state("Sound played: \(effect.rawValue)\(offset > 0 ? " from \(offset)s" : "")")
    }

    func stop(_ effect: SoundEffect) {
        guard let player = players[effect] else { return }
        if player.isPlaying { AppLogger.control.state("Sound stopped: \(effect.rawValue)") }
        player.stop()
    }

    /// Reacts to the game entering `phase`: the music follows the board, and a
    /// running timer warning never carries over into the next phase.
    func handle(phase: GamePhase) {
        let cue = SoundCue.entering(phase)
        stop(.timerWarning)
        wantedMusic = cue.music
        syncMusic()
        if let effect = cue.effect { play(effect) }
    }

    func stopAll() {
        AppLogger.control.state("All sounds stopped")
        wantedMusic = nil
        stopPreview()
        musicPlayer?.stop()
        for player in players.values { player.stop() }
    }

    /// Logs the music volume once a slider drag ends.
    func logMusicVolume() {
        AppLogger.control.state("SoundPlayer.musicVolume: \(Int((musicVolume * 100).rounded()))%")
    }

    /// Copies the audio file at `source` in as the host's own track, replacing
    /// any earlier one, and chooses it. Throws if it can't be played or copied.
    func importCustomTrack(from source: URL) throws {
        guard let musicDirectory else { throw CocoaError(.fileNoSuchFile) }
        // Picking the kept copy itself just chooses it; copying it would delete it.
        guard source.deletingLastPathComponent().standardizedFileURL != musicDirectory.standardizedFileURL else {
            soundtrack = .custom
            return
        }
        let hasScopedAccess = source.startAccessingSecurityScopedResource()
        defer { if hasScopedAccess { source.stopAccessingSecurityScopedResource() } }

        _ = try AVAudioPlayer(contentsOf: source)
        let fileManager = FileManager.default
        // Copy beside the old track first, so a failed copy leaves it playing.
        let staging = musicDirectory.deletingLastPathComponent()
            .appendingPathComponent("Music-incoming", isDirectory: true)
        try? fileManager.removeItem(at: staging)
        try fileManager.createDirectory(at: staging, withIntermediateDirectories: true)
        do {
            try fileManager.copyItem(at: source, to: staging.appendingPathComponent(source.lastPathComponent))
        } catch {
            try? fileManager.removeItem(at: staging)
            throw error
        }

        stopPreview()
        if musicTrack == .custom { releaseMusic() }
        try? fileManager.removeItem(at: musicDirectory)
        do {
            try fileManager.moveItem(at: staging, to: musicDirectory)
        } catch {
            // The old track is gone too: fall back rather than point at nothing.
            customTrackURL = nil
            if soundtrack == .custom { soundtrack = .default }
            if finalSoundtrack == .custom { finalSoundtrack = .defaultFinal }
            throw error
        }
        customTrackURL = musicDirectory.appendingPathComponent(source.lastPathComponent)
        AppLogger.database.state("Custom soundtrack added")
        if soundtrack == .custom { syncMusic() } else { soundtrack = .custom }
    }

    /// Deletes the host's own track; where it was chosen (board or Final), that
    /// list's default plays instead.
    func removeCustomTrack() {
        if previewing == .custom { stopPreview() }
        if soundtrack == .custom { soundtrack = .default }
        if finalSoundtrack == .custom { finalSoundtrack = .defaultFinal }
        if let musicDirectory { try? FileManager.default.removeItem(at: musicDirectory) }
        customTrackURL = nil
        AppLogger.database.state("Custom soundtrack removed")
    }

    /// Plays `track` once through, or stops it if it's the one previewing.
    func togglePreview(_ track: Soundtrack) {
        if previewing == track {
            stopPreview()
            return
        }
        // A track that won't load ends any running preview, so the board music resumes.
        guard let player = loadPlayer(url(for: track), name: track.rawValue) else {
            stopPreview()
            return
        }
        previewPlayer?.stop()
        player.volume = Float(musicVolume)
        previewPlayer = player
        previewing = track
        syncMusic()
        player.play()
        AppLogger.control.state("Soundtrack preview: \(track.rawValue)")
        Task { [weak self, weak player] in
            try? await Task.sleep(for: .seconds(player?.duration ?? 0))
            if let self, let player, self.previewPlayer === player { self.stopPreview() }
        }
    }

    func stopPreview() {
        guard previewing != nil else { return }
        previewPlayer?.stop()
        previewPlayer = nil
        previewing = nil
        syncMusic()
    }

    // MARK: - Private

    private func syncMusic() {
        guard let wantedMusic, musicEnabled else {
            if musicPlayer?.isPlaying == true {
                AppLogger.control.state("Music stopped: \(musicTrack?.rawValue ?? "none")")
            }
            musicPlayer?.stop()
            return
        }
        if previewing != nil {
            musicPlayer?.pause()
            return
        }
        let track = wantedMusic == .final ? finalSoundtrack : soundtrack
        if musicTrack != track {
            releaseMusic()
            musicPlayer = loadPlayer(url(for: track), name: track.rawValue)
            musicPlayer?.numberOfLoops = -1
            musicPlayer?.volume = Float(musicVolume)
            musicTrack = track
        }
        guard let player = musicPlayer, !player.isPlaying else { return }
        player.play()
        AppLogger.control.state("Music played: \(track.rawValue) (looping)")
    }

    private func releaseMusic() {
        musicPlayer?.stop()
        musicPlayer = nil
        musicTrack = nil
    }

    private func stopEffects() {
        for player in players.values { player.stop() }
    }

    private func player(for effect: SoundEffect) -> AVAudioPlayer? {
        if let existing = players[effect] { return existing }
        let player = loadPlayer(bundle.url(forResource: effect.rawValue, withExtension: effect.fileExtension), name: effect.rawValue)
        players[effect] = player
        return player
    }

    private func url(for track: Soundtrack) -> URL? {
        guard let fileName = track.fileName else { return customTrackURL }
        return bundle.url(forResource: fileName, withExtension: track.fileExtension)
    }

    private func loadPlayer(_ url: URL?, name: String) -> AVAudioPlayer? {
        guard let url else {
            AppLogger.control.error("Missing sound \(name)")
            return nil
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            return player
        } catch {
            AppLogger.control.error("Can't load sound \(name): \(error.localizedDescription)")
            return nil
        }
    }
}
