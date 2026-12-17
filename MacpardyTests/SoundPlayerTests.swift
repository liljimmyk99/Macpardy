//
//  SoundPlayerTests.swift
//  MacpardyTests
//

import XCTest
@testable import Macpardy

@MainActor
final class SoundPlayerTests: XCTestCase {

    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "SoundPlayerTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testEverySoundShipsInTheAppBundle() {
        for effect in SoundEffect.allCases {
            XCTAssertNotNil(
                Bundle.main.url(forResource: effect.rawValue, withExtension: effect.fileExtension),
                "missing \(effect.rawValue).\(effect.fileExtension)"
            )
        }
    }

    func testEverySoundtrackShipsInTheAppBundle() throws {
        for track in Soundtrack.bundled {
            let fileName = try XCTUnwrap(track.fileName, track.rawValue)
            XCTAssertNotNil(
                Bundle.main.url(forResource: fileName, withExtension: track.fileExtension),
                "missing \(fileName).\(track.fileExtension)"
            )
        }
    }

    func testSoundtrackAndVolumeDefaults() {
        let player = SoundPlayer(defaults: defaults)
        XCTAssertEqual(player.soundtrack, .boardRoom)
        XCTAssertEqual(player.musicVolume, SoundPlayer.defaultMusicVolume)
    }

    func testSoundtrackAndVolumeAreRemembered() {
        let player = SoundPlayer(defaults: defaults)
        player.soundtrack = .retroArcade
        player.musicVolume = 0.6

        let relaunched = SoundPlayer(defaults: defaults)
        XCTAssertEqual(relaunched.soundtrack, .retroArcade)
        XCTAssertEqual(relaunched.musicVolume, 0.6)
    }

    func testUnknownStoredSoundtrackFallsBackToDefault() {
        defaults.set("removedTrack", forKey: "sound.soundtrack")
        defaults.set(7.0, forKey: "sound.musicVolume")
        let player = SoundPlayer(defaults: defaults)
        XCTAssertEqual(player.soundtrack, .default)
        XCTAssertEqual(player.musicVolume, 1)
    }

    func testPreviewTogglesOff() {
        let player = SoundPlayer(defaults: defaults)
        player.togglePreview(.loungeKeys)
        XCTAssertEqual(player.previewing, .loungeKeys)
        player.togglePreview(.retroArcade)
        XCTAssertEqual(player.previewing, .retroArcade)
        player.togglePreview(.retroArcade)
        XCTAssertNil(player.previewing)
    }

    // MARK: - Your own track

    private func makeMusicDirectory() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("SoundPlayerTests-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func makeAudioFile(named name: String) throws -> URL {
        let source = try XCTUnwrap(Bundle.main.url(forResource: "incorrect", withExtension: "wav"))
        let folder = makeMusicDirectory()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(name)
        try FileManager.default.copyItem(at: source, to: url)
        return url
    }

    func testImportingATrackCopiesItAndChoosesIt() throws {
        let music = makeMusicDirectory()
        let player = SoundPlayer(defaults: defaults, musicDirectory: music)
        try player.importCustomTrack(from: makeAudioFile(named: "party mix.wav"))

        XCTAssertEqual(player.soundtrack, .custom)
        XCTAssertEqual(player.customTrackURL?.lastPathComponent, "party mix.wav")

        let relaunched = SoundPlayer(defaults: defaults, musicDirectory: music)
        XCTAssertEqual(relaunched.soundtrack, .custom)
        XCTAssertEqual(relaunched.customTrackURL?.lastPathComponent, "party mix.wav")
    }

    func testImportingAgainReplacesTheTrack() throws {
        let music = makeMusicDirectory()
        let player = SoundPlayer(defaults: defaults, musicDirectory: music)
        try player.importCustomTrack(from: makeAudioFile(named: "one.wav"))
        try player.importCustomTrack(from: makeAudioFile(named: "two.wav"))

        let kept = try FileManager.default.contentsOfDirectory(atPath: music.path)
        XCTAssertEqual(kept, ["two.wav"])
    }

    func testAFileThatIsNotAudioIsRefused() throws {
        let music = makeMusicDirectory()
        let folder = makeMusicDirectory()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let notAudio = folder.appendingPathComponent("notes.wav")
        try Data("not audio".utf8).write(to: notAudio)

        let player = SoundPlayer(defaults: defaults, musicDirectory: music)
        XCTAssertThrowsError(try player.importCustomTrack(from: notAudio))
        XCTAssertNil(player.customTrackURL)
        XCTAssertEqual(player.soundtrack, .default)
    }

    func testRemovingTheChosenTrackFallsBackToDefault() throws {
        let music = makeMusicDirectory()
        let player = SoundPlayer(defaults: defaults, musicDirectory: music)
        try player.importCustomTrack(from: makeAudioFile(named: "mix.wav"))
        player.removeCustomTrack()

        XCTAssertNil(player.customTrackURL)
        XCTAssertEqual(player.soundtrack, .default)
        XCTAssertFalse(FileManager.default.fileExists(atPath: music.path))
    }

    func testImportedTrackCanBeTheFinalMusic() throws {
        let music = makeMusicDirectory()
        let player = SoundPlayer(defaults: defaults, musicDirectory: music)
        try player.importCustomTrack(from: makeAudioFile(named: "final mix.wav"))
        player.soundtrack = .loungeKeys
        player.finalSoundtrack = .custom

        let relaunched = SoundPlayer(defaults: defaults, musicDirectory: music)
        XCTAssertEqual(relaunched.finalSoundtrack, .custom)
        XCTAssertEqual(relaunched.soundtrack, .loungeKeys)
    }

    func testRemovingTheTrackResetsTheFinalMusicToo() throws {
        let player = SoundPlayer(defaults: defaults, musicDirectory: makeMusicDirectory())
        try player.importCustomTrack(from: makeAudioFile(named: "mix.wav"))
        player.finalSoundtrack = .custom
        player.removeCustomTrack()

        XCTAssertEqual(player.finalSoundtrack, .defaultFinal)
        XCTAssertEqual(player.soundtrack, .default)
    }

    func testChosenCustomFinalTrackWithNoFileFallsBack() {
        defaults.set(Soundtrack.custom.rawValue, forKey: "sound.finalSoundtrack")
        let player = SoundPlayer(defaults: defaults, musicDirectory: makeMusicDirectory())
        XCTAssertEqual(player.finalSoundtrack, .defaultFinal)
    }

    func testChosenCustomTrackWithNoFileFallsBackToDefault() {
        defaults.set(Soundtrack.custom.rawValue, forKey: "sound.soundtrack")
        let player = SoundPlayer(defaults: defaults, musicDirectory: makeMusicDirectory())
        XCTAssertEqual(player.soundtrack, .default)
    }

    func testSoundsAreOnByDefault() {
        let player = SoundPlayer(defaults: defaults)
        XCTAssertTrue(player.effectsEnabled)
        XCTAssertTrue(player.musicEnabled)
    }

    func testSwitchesAreRemembered() {
        let player = SoundPlayer(defaults: defaults)
        player.effectsEnabled = false
        player.musicEnabled = false

        let relaunched = SoundPlayer(defaults: defaults)
        XCTAssertFalse(relaunched.effectsEnabled)
        XCTAssertFalse(relaunched.musicEnabled)
    }

    func testBoardAndFinalQuestionHaveTheirOwnMusic() {
        XCTAssertEqual(SoundCue.entering(.board).music, .board)
        XCTAssertEqual(SoundCue.entering(.finalMacpardyQuestion).music, .final)
        for phase in GamePhase.allCases where phase != .board && phase != .finalMacpardyQuestion {
            XCTAssertNil(SoundCue.entering(phase).music, phase.rawValue)
        }
    }

    func testFinalSoundtrackDefaultsAndIsRemembered() {
        let player = SoundPlayer(defaults: defaults, musicDirectory: makeMusicDirectory())
        XCTAssertEqual(player.finalSoundtrack, .suddenDeathFinale)
        player.finalSoundtrack = .lastTally

        let relaunched = SoundPlayer(defaults: defaults, musicDirectory: makeMusicDirectory())
        XCTAssertEqual(relaunched.finalSoundtrack, .lastTally)
        XCTAssertEqual(relaunched.soundtrack, .default, "the board choice is separate")
    }

    func testStoredTracksFromTheWrongListFallBack() {
        defaults.set(Soundtrack.lastTally.rawValue, forKey: "sound.soundtrack")
        defaults.set(Soundtrack.retroArcade.rawValue, forKey: "sound.finalSoundtrack")
        let player = SoundPlayer(defaults: defaults, musicDirectory: makeMusicDirectory())
        XCTAssertEqual(player.soundtrack, .default)
        XCTAssertEqual(player.finalSoundtrack, .defaultFinal)
    }

    func testBoardAndFinalListsCoverEveryBundledTrackOnce() {
        XCTAssertEqual(Set(Soundtrack.board + Soundtrack.final), Set(Soundtrack.bundled))
        XCTAssertTrue(Set(Soundtrack.board).isDisjoint(with: Soundtrack.final))
    }

    func testDailyDoubleAndFinalHaveTheirOwnSting() {
        XCTAssertEqual(SoundCue.entering(.dailyDouble).effect, .dailyDouble)
        XCTAssertEqual(SoundCue.entering(.finalMacpardyCategory).effect, .finalMacpardy)
    }

    func testOtherPhasesAreSilent() {
        let silent: [GamePhase] = [.setup, .board, .question, .answer, .finalMacpardyQuestion, .finalMacpardyAnswer]
        for phase in silent {
            XCTAssertNil(SoundCue.entering(phase).effect, phase.rawValue)
        }
    }
}
