//
//  SoundSettingsPane.swift
//  Macpardy
//

import SwiftUI
import UniformTypeIdentifiers

/// Bound straight to `SoundPlayer.shared` (not `@AppStorage`, which the
/// player's cached values would miss), so the toolbar's Sound menu and this
/// pane always agree.
struct SoundSettingsPane: View {

    @Bindable private var sound = SoundPlayer.shared
    @State private var showImporter = false
    @State private var importError: String?

    var body: some View {
        Form {
            Section {
                Toggle("control.toolbar.sound.effects", isOn: $sound.effectsEnabled)
                Toggle("control.toolbar.sound.music", isOn: $sound.musicEnabled)
            }
            Section("control.toolbar.sound.soundtrack") {
                ForEach(Soundtrack.board) { track in
                    SoundtrackRow(track: track, selection: $sound.soundtrack)
                }
                Slider(value: $sound.musicVolume, in: 0...1) {
                    Text("settings.sound.music_volume")
                } onEditingChanged: { editing in
                    if !editing { sound.logMusicVolume() }
                }
            }
            Section {
                ForEach(Soundtrack.final) { track in
                    SoundtrackRow(track: track, selection: $sound.finalSoundtrack)
                }
                if sound.customTrackURL != nil {
                    SoundtrackRow(track: .custom, selection: $sound.finalSoundtrack)
                }
            } header: {
                Text("control.toolbar.sound.final_soundtrack")
            } footer: {
                Text("settings.sound.final_soundtrack.footer")
            }
            Section {
                if sound.customTrackURL != nil {
                    SoundtrackRow(track: .custom, selection: $sound.soundtrack)
                }
                HStack {
                    LoggedButton("settings.sound.add_track", log: "Settings › Sound › Add audio file") {
                        showImporter = true
                    }
                    if sound.customTrackURL != nil {
                        LoggedButton("settings.sound.remove_track", log: "Settings › Sound › Remove audio file", role: .destructive) {
                            sound.removeCustomTrack()
                        }
                    }
                }
            } header: {
                Text("settings.sound.your_track")
            } footer: {
                Text("settings.sound.your_track.footer")
            }
        }
        .formStyle(.grouped)
        .onDisappear { sound.stopPreview() }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.audio]) { result in
            UIActionLog.filePicked("file importer 'Soundtrack'", result)
            guard case .success(let url) = result else { return }
            do {
                try sound.importCustomTrack(from: url)
            } catch {
                importError = error.localizedDescription
            }
        }
        .logPresentation("file importer 'Soundtrack'", isPresented: showImporter)
        .alert("settings.sound.add_track.error", isPresented: Binding(
            get: { importError != nil },
            set: { if !$0 { importError = nil } }
        )) {
            LoggedButton("common.ok", log: "Settings › Sound › Add audio file error › OK") {}
        } message: {
            Text(verbatim: importError ?? "")
        }
        .logPresentation("alert 'Add audio file error'", isPresented: importError != nil)
    }
}
