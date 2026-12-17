//
//  Soundtrack.swift
//  Macpardy
//

import Foundation

/// A music loop the host can choose (#123): one for the board, one for the
/// Final Macpardy question. Raw values are what's remembered in `UserDefaults`.
/// `custom` is the host's own audio file, which `SoundPlayer` keeps; the others
/// ship in `Resources/Sounds`.
enum Soundtrack: String, CaseIterable, Identifiable {
    case boardRoom
    case thinkingRoom
    case loungeKeys
    case retroArcade
    case countdownPulse
    case custom
    case suddenDeathFinale
    case lastTally

    static let `default` = Soundtrack.boardRoom
    static let defaultFinal = Soundtrack.suddenDeathFinale

    /// The tracks that ship with the app.
    static let bundled = allCases.filter { $0 != .custom }

    /// Choices for the board music; `custom` is offered only once it's added.
    static let board: [Soundtrack] = [.boardRoom, .thinkingRoom, .loungeKeys, .retroArcade, .countdownPulse]

    /// Choices for the Final Macpardy music; `custom` is offered only once it's added.
    static let final: [Soundtrack] = [.suddenDeathFinale, .lastTally]

    var id: Self { self }

    /// The `.wav` in `Resources/Sounds`; nil for `custom`.
    var fileName: String? {
        switch self {
        case .boardRoom: "background_music"
        case .thinkingRoom: "music_thinking_room"
        case .suddenDeathFinale: "final_sudden_death_finale"
        case .lastTally: "final_the_last_tally"
        case .loungeKeys: "music_lounge_keys"
        case .retroArcade: "music_retro_arcade"
        case .countdownPulse: "music_countdown_pulse"
        case .custom: nil
        }
    }

    var fileExtension: String {
        switch self {
        case .thinkingRoom, .suddenDeathFinale, .lastTally: "mp3"
        case .boardRoom, .loungeKeys, .retroArcade, .countdownPulse, .custom: "wav"
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .boardRoom: "sound.soundtrack.board_room"
        case .thinkingRoom: "sound.soundtrack.thinking_room"
        case .suddenDeathFinale: "sound.soundtrack.sudden_death_finale"
        case .lastTally: "sound.soundtrack.last_tally"
        case .loungeKeys: "sound.soundtrack.lounge_keys"
        case .retroArcade: "sound.soundtrack.retro_arcade"
        case .countdownPulse: "sound.soundtrack.countdown_pulse"
        case .custom: "sound.soundtrack.custom"
        }
    }

    var caption: LocalizedStringResource {
        switch self {
        case .boardRoom: "sound.soundtrack.board_room.caption"
        case .thinkingRoom: "sound.soundtrack.thinking_room.caption"
        case .suddenDeathFinale: "sound.soundtrack.sudden_death_finale.caption"
        case .lastTally: "sound.soundtrack.last_tally.caption"
        case .loungeKeys: "sound.soundtrack.lounge_keys.caption"
        case .retroArcade: "sound.soundtrack.retro_arcade.caption"
        case .countdownPulse: "sound.soundtrack.countdown_pulse.caption"
        case .custom: "sound.soundtrack.custom.caption"
        }
    }
}
