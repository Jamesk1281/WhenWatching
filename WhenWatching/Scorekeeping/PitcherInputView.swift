//
//  PitcherPromptView.swift
//  WhenWatching
//
//  Created by James . on 7/27/24.
//

import SwiftUI

struct PitcherInputView: View {
    @ObservedObject var viewModel: ScorekeepingViewModel
    
    var body: some View {
        if viewModel.inputtingPitcher {
            ZStack {
                pitcherInputOverlayShadow
                overlayBackground
                VStack(alignment: .center, spacing: 15) {
                    makePitcherInputField(top: viewModel.top)
                    submitButton
                }
            }
        }
    }
    var pitcherInputOverlayShadow: some View {
        overlayShadow
            .onTapGesture {
                withAnimation {
                    viewModel.inputtingPitcher = false
                }
            }
    }
    var submitButton: some View {
        Button("Submit") {
            if viewModel.top {
                let newPitcher = MLBPlayer(name: viewModel.currentPitcher.name, team: viewModel.homeTeam, position: "SP", inningsPitched: [])
                viewModel.homePitcher = newPitcher
            } else {
                let newPitcher = MLBPlayer(name: viewModel.currentPitcher.name, team: viewModel.awayTeam, position: "SP", inningsPitched: [])
                viewModel.awayPitcher = newPitcher
            }
            withAnimation {
                viewModel.inputtingPitcher = false
            }
        }
        .disabled(viewModel.currentPitcher.name == "")
    }
    
    func makePitcherInputField(top: Bool) -> some View {
        if top {
            return TextField("Current \(viewModel.homeTeam) Pitcher", text: $viewModel.homePitcher.name)
                .autocorrectionDisabled()
        } else {
            return TextField("Current \(viewModel.awayTeam) Pitcher", text: $viewModel.awayPitcher.name)
                .autocorrectionDisabled()
        }
    }
}

#Preview {
    PitcherInputView(viewModel: ScorekeepingViewModel())
}
