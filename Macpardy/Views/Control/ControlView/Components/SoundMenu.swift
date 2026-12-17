//
//  SoundMenu.swift
//  Macpardy
//
//  Toolbar menu that switches sound effects and background music on or off,
//  and picks the board and Final Macpardy soundtracks.
//

import SwiftUI

struct SoundMenu: View {
    @Bindable private var sound = SoundPlayer.shared

    var body: some View {
        Menu {
            Toggle("control.toolbar.sound.effects", isOn: $sound.effectsEnabled)
            Toggle("control.toolbar.sound.music", isOn: $sound.musicEnabled)
            Picker("control.toolbar.sound.soundtrack", selection: $sound.soundtrack) {
                ForEach(Soundtrack.board) { track in
                    Text(track.title).tag(track)
                }
                if let url = sound.customTrackURL {
                    Text(verbatim: url.lastPathComponent).tag(Soundtrack.custom)
                }
            }
            Picker("control.toolbar.sound.final_soundtrack", selection: $sound.finalSoundtrack) {
                ForEach(Soundtrack.final) { track in
                    Text(track.title).tag(track)
                }
                if let url = sound.customTrackURL {
                    Text(verbatim: url.lastPathComponent).tag(Soundtrack.custom)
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
