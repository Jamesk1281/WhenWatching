//
//  ScorekeeperView.swift
//  WhenWatching
//
//  Created by James . on 7/9/24.
//
import SwiftUI
import SwiftData

struct ScorekeeperView: View {
    @Environment(\.modelContext) var modelContext
    @Environment(\.scenePhase) private var scenePhase
    
    var homeTeam = ""
    var awayTeam = ""
    var homeScore = 0
    var awayScore = 0
    var outs = 0
    
    @ObservedObject var viewModel: ScorekeepingViewModel
    
    init(viewModel: ScorekeepingViewModel) {
        self.viewModel = viewModel
        
        self.homeTeam = viewModel.homeTeam
        self.awayTeam = viewModel.awayTeam
        self.homeScore = viewModel.homeScore
        self.awayScore = viewModel.awayScore
        self.outs = viewModel.outs
    }

    var body: some View {
        VStack {
            scoreboard 
            lineupButtons
            Spacer()
            inputPitcherSection
            Spacer()
            inputBatterSection
            inputResultButton
        }
        .overlay(PitcherInputView(viewModel: viewModel))
        .overlay(ResultInputView(viewModel: viewModel))
        .toolbar {
            Button("End Game") {
                viewModel.finalizeGame(game: viewModel.game)
                modelContext.insert(viewModel.game)
            }
        }
//        .onChange(of: scenePhase) { phase in
//            if phase == .background {
//                // Save here
//            }
//        }
    }
    
    var scoreboard: some View {
        ScoreboardView(homeTeam: viewModel.homeTeam, awayTeam: viewModel.awayTeam, homeScore: viewModel.homeScore, awayScore: viewModel.homeScore, outs: viewModel.outs, inning: viewModel.inning, top: viewModel.top)
    }
    
    @ViewBuilder
    var inputPitcherSection: some View {
        if viewModel.currentPitcher.name.isEmpty {
            inputPitcherButton.padding()
        } else {
            drawPitcherCard(for: viewModel.currentPitcher)
        }
    }
    @ViewBuilder
    var inputBatterSection: some View {
        if viewModel.top {
            if viewModel.awayBattingOrder.count != 9 {
                currentBatterInput
            } else {
                drawBatterCard(for: viewModel.currentBatter)
            }
        } else {
            if viewModel.homeBattingOrder.count != 9 {
                currentBatterInput
            } else {
                drawBatterCard(for: viewModel.currentBatter)
            }
        }
    }
    var inputPitcherButton: some View {
        Button("Input Pitcher") {
            withAnimation {
                viewModel.inputtingPitcher = true
            }
        }
    }
    
    var lineupButtons: some View {
        HStack {
            NavigationLink(destination: LineupView(battingOrder: viewModel.homeBattingOrder, pitcher: viewModel.homePitcher, team: viewModel.homeTeam)) {
                Text("Lineup")
            }
            Spacer()
            NavigationLink(destination: LineupView(battingOrder: viewModel.awayBattingOrder, pitcher: viewModel.awayPitcher, team: viewModel.awayTeam)) {
                Text("Lineup")
            }
        }
    }
    
    var inputResultButton: some View {
        Button("Input Result") { withAnimation { viewModel.inputtingResult = true } }
            .disabled(viewModel.currentBatter.name == "" || viewModel.currentBatter.position == "" || viewModel.currentBatter.position == "Defensive Position")
    }
    
    var currentBatterInput: some View {
        let defensivePositions = viewModel.top ? viewModel.awayDefensivePositionsRemaining : viewModel.homeDefensivePositionsRemaining
        return HStack {
            TextField("Current Batter", text: $viewModel.currentBatter.name)
                .autocorrectionDisabled()
            if viewModel.inputtingPinchHitter.0 {
                Text(viewModel.currentBatter.position)
            } else {
                Picker("Position", selection: $viewModel.currentBatter.position) {
                    ForEach(defensivePositions, id: \.self) { position in
                        Text(position)
                    }
                }
            }
        }.padding()
    }
    func drawPitcherCard(for player: MLBPlayer) -> some View {
        HStack {
            VStack(alignment: .leading) {
                NavigationLink(destination: PlayerDetailView(player: player)) {
                    Text("\(player.name) • \(player.position)")
                }
                    .fontWeight(.bold)
                Text(player.team).foregroundColor(.gray)
            }
            Spacer()
            VStack(alignment: .leading) {
                Text("ERA: \(player.era)")
                Text("WHIP: \(player.whip)")
                Text("SO: \(player.strikeouts)")
                Text("IP: \(player.inningsPitched.count)")
            }
            Spacer()
            Text(player.isPitcher ? "Pitching" : "At Bat")
        }.padding()
    
    }
    func drawBatterCard(for player: MLBPlayer) -> some View {
        HStack {
            VStack(alignment: .leading) {
                NavigationLink(destination: PlayerDetailView(player: player)) {
                    Text("\(player.name) • \(player.position)")
                        .fontWeight(.bold)
                }
                Text(player.team).foregroundColor(.gray)
            }
            Spacer()
            VStack(alignment: .leading) {
                Text("AVG: \(player.battingAverage)")
                Text("RBI: \(player.RBIs)")
                Text("HR: \(player.HRs)")
                Text("OPS: \(player.ops)")
            }
            Spacer()
            VStack(spacing: 10) {
                Text(player.isPitcher ? "Pitching" : "At Bat")
                Button("Pinch Hitter") {
                    if viewModel.top {
                        let oldBatter = viewModel.currentBatter
                        let oldBatterIndex = viewModel.awayBattingOrder.firstIndex(of: player)
                        viewModel.awayBattingOrder.remove(at: oldBatterIndex!)
                        viewModel.currentBatter.position = oldBatter.position
                        viewModel.currentBatter.name = ""
                        viewModel.inputtingPinchHitter = (true, oldBatterIndex!)
                    }
                }
            }
        }.padding()
    }
}

#Preview {
    ScorekeeperView(viewModel: ScorekeepingViewModel())
}

/*
 prompt teams
 prompt inning, outs, score if after first pitch
 prompt situation if after first pitch
 
 prompt pitcher with search bar, show bases layout
 prompt current batter with search bar
 prompt result
 prompt current batter again with search bar
 */
