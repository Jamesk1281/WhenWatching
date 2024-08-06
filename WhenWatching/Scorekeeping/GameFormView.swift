//
//  GameFormView.swift
//  WhenWatching
//
//  Created by James . on 7/14/24.
//

import SwiftUI
import SwiftData

struct GameFormView: View {
    
    @ObservedObject var viewModel: ScorekeepingViewModel
    
    var body: some View {
        Form {
            teamFields
            hasGameStartedToggle
            if viewModel.gameStarted {
                Section { inningFields }
                outsField
                scoreFields
            }
        }
        startScoringButton
    }
    
    var scoreFields: some View {
        Section {
            Stepper("Home Score: \(viewModel.homeScore)", value: $viewModel.homeScore)
                .onChange(of: viewModel.homeScore) {
                    if viewModel.homeScore < 0 { viewModel.homeScore = 0 }
                }
            Stepper("Away Score: \(viewModel.awayScore)", value: $viewModel.awayScore)
                .onChange(of: viewModel.awayScore) {
                    if viewModel.awayScore < 0 { viewModel.awayScore = 0 }
                }
        }
    }
    var outsField: some View {
        Stepper("\(viewModel.outs) Outs", value: $viewModel.outs)
            .onChange(of: viewModel.outs) {
                if viewModel.outs < 0 { viewModel.outs = 0 } else if viewModel.outs > 3 { viewModel.outs = 3 }
            }
    }
    var inningFields: some View {
        Section {
            Stepper("\(viewModel.top ? "Top of the " : "Bottom of the ")\(ordinalSuffix(of: viewModel.inning)) Inning", value: $viewModel.inning)
                .onChange(of: viewModel.inning) {
                    if viewModel.inning < 1 { viewModel.inning = 1 }
                }
            Picker("", selection: $viewModel.top) {
                Image(systemName: "arrowtriangle.up.fill").tag(true)
                Image(systemName: "arrowtriangle.down.fill").tag(false)
            }.pickerStyle(.segmented)
        }
    }
    var teamFields: some View {
        Section {
            Picker("Home Team", selection: $viewModel.homeTeam) {
                ForEach(MLBTeams, id: \.self) { team in
                    Text(team).tag(team)
                }
            }
            Picker("Away Team", selection: $viewModel.awayTeam) {
                ForEach(MLBTeams, id: \.self) { team in
                    Text(team).tag(team)
                }
            }
        }
    }
    var hasGameStartedToggle: some View {
        Toggle("Game Has Started", isOn: $viewModel.gameStarted)
    }
    var startScoringButton: some View {
        NavigationLink("Start Scoring", destination: ScorekeeperView(viewModel: viewModel))
            .disabled(viewModel.homeTeam == "" || viewModel.awayTeam == "" || viewModel.homeTeam == viewModel.awayTeam)
    }
}

#Preview {
    GameFormView(viewModel: ScorekeepingViewModel())
}
