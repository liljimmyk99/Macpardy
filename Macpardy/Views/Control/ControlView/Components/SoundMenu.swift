//
//  SoundMenu.swift
//  Macpardy
//
//  Toolbar menu that switches sound effects and background music on or off,
//  and picks the soundtrack.
//

import SwiftUI

struct SoundMenu: View {
    @Bindable private var sound = SoundPlayer.shared

    var body: some View {
        Menu {
            Toggle("control.toolbar.sound.effects", isOn: $sound.effectsEnabled)
            Toggle("control.toolbar.sound.music", isOn: $sound.musicEnabled)
            Picker("control.toolbar.sound.soundtrack", selection: $sound.soundtrack) {
                ForEach(Soundtrack.allCases) { track in
                    Text(track.title).tag(track)
                }
            }
        } label: {
            Label(
                "control.toolbar.sound",
                systemImage: sound.effectsEnabled || sound.musicEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill"
            )
        }
        .help("control.toolbar.sound.help")
    }
}
