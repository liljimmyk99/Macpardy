//
//  SoundSettingsPane.swift
//  Macpardy
//

import SwiftUI

/// Bound straight to `SoundPlayer.shared` (not `@AppStorage`, which the
/// player's cached values would miss), so the toolbar's Sound menu and this
/// pane always agree.
struct SoundSettingsPane: View {

    @Bindable private var sound = SoundPlayer.shared

    var body: some View {
        Form {
            Section {
                Toggle("control.toolbar.sound.effects", isOn: $sound.effectsEnabled)
                Toggle("control.toolbar.sound.music", isOn: $sound.musicEnabled)
            }
            Section("control.toolbar.sound.soundtrack") {
                ForEach(Soundtrack.allCases) { track in
                    SoundtrackRow(track: track)
                }
                Slider(value: $sound.musicVolume, in: 0...1) {
                    Text("settings.sound.music_volume")
                } onEditingChanged: { editing in
                    if !editing { sound.logMusicVolume() }
                }
            }
        }
        .formStyle(.grouped)
        .onDisappear { sound.stopPreview() }
    }
}
