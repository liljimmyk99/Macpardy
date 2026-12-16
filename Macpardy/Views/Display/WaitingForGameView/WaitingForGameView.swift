//
//  WaitingForGameView.swift
//  Macpardy
//
//  What the Display shows while no game is selected: before the host picks
//  one, and after a game is completed (#82).
//

import SwiftUI

struct WaitingForGameView: View {

    var body: some View {
        VStack(spacing: 32) {
            Text("launch.title")
                .font(MacpardyTheme.launchTitleFont)
                .foregroundStyle(MacpardyTheme.gold)
                .shadow(color: .black, radius: 0, x: 3, y: 3)
                .padding(.horizontal, 48)
                .padding(.vertical, 18)
                .background(MacpardyTheme.tileBlue)

            Text("display.waiting_for_game")
                .font(.title)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MacpardyTheme.boardBlue)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    WaitingForGameView()
        .frame(width: 960, height: 540)
}
