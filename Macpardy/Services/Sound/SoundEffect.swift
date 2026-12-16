//
//  SoundEffect.swift
//  Macpardy
//

import Foundation

/// A sound effect the app can play. Raw values are the file names in `Resources/Sounds`.
/// The background music is a `Soundtrack`, not an effect.
enum SoundEffect: String, CaseIterable {
    case incorrect
    case timerWarning = "timer_warning"
    case dailyDouble = "daily_double"
    case finalMacpardy = "final_macpardy"

    var fileExtension: String { "wav" }
}

/// What the sound should do when the game enters a phase.
struct SoundCue: Equatable {
    /// Which music loop plays in a phase.
    enum Music: Equatable {
        /// The host's board soundtrack.
        case board
        /// The host's Final Macpardy soundtrack, while teams write their answers.
        case final
    }

    /// Plays once, if any.
    var effect: SoundEffect?
    /// The music that should be playing in this phase, if any.
    var music: Music?

    static func entering(_ phase: GamePhase) -> SoundCue {
        switch phase {
        case .board: SoundCue(effect: nil, music: .board)
        case .dailyDouble: SoundCue(effect: .dailyDouble, music: nil)
        case .finalMacpardyCategory: SoundCue(effect: .finalMacpardy, music: nil)
        case .finalMacpardyQuestion: SoundCue(effect: nil, music: .final)
        case .setup, .question, .answer, .finalMacpardyAnswer:
            SoundCue(effect: nil, music: nil)
        }
    }
}
