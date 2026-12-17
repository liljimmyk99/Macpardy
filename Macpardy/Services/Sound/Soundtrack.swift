//
//  Soundtrack.swift
//  Macpardy
//

import Foundation

/// A background music loop the host can choose (#123). Raw values are what's
/// remembered in `UserDefaults`. `custom` is the host's own audio file, which
/// `SoundPlayer` keeps; the others ship in `Resources/Sounds`.
enum Soundtrack: String, CaseIterable, Identifiable {
    case boardRoom
    case loungeKeys
    case retroArcade
    case countdownPulse
    case custom

    static let `default` = Soundtrack.boardRoom

    /// The tracks that ship with the app.
    static let bundled = allCases.filter { $0 != .custom }

    var id: Self { self }

    /// The `.wav` in `Resources/Sounds`; nil for `custom`.
    var fileName: String? {
        switch self {
        case .boardRoom: "background_music"
        case .loungeKeys: "music_lounge_keys"
        case .retroArcade: "music_retro_arcade"
        case .countdownPulse: "music_countdown_pulse"
        case .custom: nil
        }
    }

    var fileExtension: String { "wav" }

    var title: LocalizedStringResource {
        switch self {
        case .boardRoom: "sound.soundtrack.board_room"
        case .loungeKeys: "sound.soundtrack.lounge_keys"
        case .retroArcade: "sound.soundtrack.retro_arcade"
        case .countdownPulse: "sound.soundtrack.countdown_pulse"
        case .custom: "sound.soundtrack.custom"
        }
    }

    var caption: LocalizedStringResource {
        switch self {
        case .boardRoom: "sound.soundtrack.board_room.caption"
        case .loungeKeys: "sound.soundtrack.lounge_keys.caption"
        case .retroArcade: "sound.soundtrack.retro_arcade.caption"
        case .countdownPulse: "sound.soundtrack.countdown_pulse.caption"
        case .custom: "sound.soundtrack.custom.caption"
        }
    }
}
