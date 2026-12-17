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

    func testEverySoundtrackShipsInTheAppBundle() {
        for track in Soundtrack.allCases {
            XCTAssertNotNil(
                Bundle.main.url(forResource: track.fileName, withExtension: track.fileExtension),
                "missing \(track.fileName).\(track.fileExtension)"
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

    func testMusicPlaysOnTheBoardOnly() {
        XCTAssertTrue(SoundCue.entering(.board).playsMusic)
        for phase in GamePhase.allCases where phase != .board {
            XCTAssertFalse(SoundCue.entering(phase).playsMusic, phase.rawValue)
        }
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
