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
/// Effects and music have separate on/off switches; those, the chosen soundtrack
/// and the music volume are remembered between launches.
/// A missing or unreadable sound file is logged and skipped; it never stops the game.
@Observable
final class SoundPlayer {

    static let shared = SoundPlayer()

    static let defaultMusicVolume = 0.25

    private enum Key {
        static let effects = "sound.effectsEnabled"
        static let music = "sound.musicEnabled"
        static let soundtrack = "sound.soundtrack"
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

    /// Switching tracks while the board music plays switches it straight away.
    var soundtrack: Soundtrack {
        didSet {
            guard soundtrack != oldValue else { return }
            AppLogger.control.change("SoundPlayer.soundtrack", from: oldValue.rawValue, to: soundtrack.rawValue)
            defaults.set(soundtrack.rawValue, forKey: Key.soundtrack)
            musicPlayer?.stop()
            musicPlayer = nil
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

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let bundle: Bundle
    @ObservationIgnored private var players: [SoundEffect: AVAudioPlayer] = [:]
    @ObservationIgnored private var musicPlayer: AVAudioPlayer?
    @ObservationIgnored private var previewPlayer: AVAudioPlayer?
    @ObservationIgnored private var wantsMusic = false

    init(defaults: UserDefaults = .standard, bundle: Bundle = .main) {
        self.defaults = defaults
        self.bundle = bundle
        self.effectsEnabled = defaults.object(forKey: Key.effects) as? Bool ?? true
        self.musicEnabled = defaults.object(forKey: Key.music) as? Bool ?? true
        self.soundtrack = defaults.string(forKey: Key.soundtrack).flatMap(Soundtrack.init(rawValue:)) ?? .default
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
        wantsMusic = cue.playsMusic
        syncMusic()
        if let effect = cue.effect { play(effect) }
    }

    func stopAll() {
        AppLogger.control.state("All sounds stopped")
        wantsMusic = false
        stopPreview()
        musicPlayer?.stop()
        for player in players.values { player.stop() }
    }

    /// Logs the music volume once a slider drag ends.
    func logMusicVolume() {
        AppLogger.control.state("SoundPlayer.musicVolume: \(Int((musicVolume * 100).rounded()))%")
    }

    /// Plays `track` once through, or stops it if it's the one previewing.
    func togglePreview(_ track: Soundtrack) {
        if previewing == track {
            stopPreview()
            return
        }
        // A track that won't load ends any running preview, so the board music resumes.
        guard let player = loadPlayer(track.fileName, track.fileExtension) else {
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
        guard wantsMusic, musicEnabled else {
            if musicPlayer?.isPlaying == true {
                AppLogger.control.state("Music stopped: \(soundtrack.rawValue)")
            }
            musicPlayer?.stop()
            return
        }
        if previewing != nil {
            musicPlayer?.pause()
            return
        }
        if musicPlayer == nil {
            musicPlayer = loadPlayer(soundtrack.fileName, soundtrack.fileExtension)
            musicPlayer?.numberOfLoops = -1
            musicPlayer?.volume = Float(musicVolume)
        }
        guard let player = musicPlayer, !player.isPlaying else { return }
        player.play()
        AppLogger.control.state("Music played: \(soundtrack.rawValue) (looping)")
    }

    private func stopEffects() {
        for player in players.values { player.stop() }
    }

    private func player(for effect: SoundEffect) -> AVAudioPlayer? {
        if let existing = players[effect] { return existing }
        let player = loadPlayer(effect.rawValue, effect.fileExtension)
        players[effect] = player
        return player
    }

    private func loadPlayer(_ name: String, _ fileExtension: String) -> AVAudioPlayer? {
        guard let url = bundle.url(forResource: name, withExtension: fileExtension) else {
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
