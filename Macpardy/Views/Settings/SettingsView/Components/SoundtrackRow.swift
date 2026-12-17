//
//  SoundtrackRow.swift
//  Macpardy
//

import SwiftUI

/// One soundtrack in Settings > Sound: a preview button, and the row itself
/// chooses it for `selection` (the board or the Final soundtrack).
struct SoundtrackRow: View {

    let track: Soundtrack
    @Binding var selection: Soundtrack
    @Bindable private var sound = SoundPlayer.shared

    private var isPreviewing: Bool { sound.previewing == track }
    private var isChosen: Bool { selection == track }

    private var title: Text {
        if track == .custom, let url = sound.customTrackURL {
            Text(verbatim: url.lastPathComponent)
        } else {
            Text(track.title)
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            LoggedButton(log: "Settings › Sound › Preview \(track.rawValue)") {
                sound.togglePreview(track)
            } label: {
                Image(systemName: isPreviewing ? "stop.circle.fill" : "play.circle.fill")
                    .font(.title2)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(Text(isPreviewing ? "settings.sound.stop_preview" : "settings.sound.preview"))

            LoggedButton(log: "Settings › Sound › Soundtrack \(track.rawValue)") {
                selection = track
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        title
                        Text(track.caption)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if isChosen {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.tint)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isChosen ? .isSelected : [])
        }
    }
}
