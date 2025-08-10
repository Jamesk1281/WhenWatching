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
    
    @ObservedObject var game: MLBGame
    
    var body: some View {
        VStack {
            ScoreboardView(game: game)
            lineupButtons
            Spacer()
            inputPitcherSection
            Spacer()
            inputBatterSection
            inputResultButton
        }
        .overlay(PitcherInputView(game: game))
        .overlay(ResultInputView(game: game))
        .toolbar { homeButton }
    }
    
    @ViewBuilder
    var inputPitcherSection: some View {
        if game.currentPitcher.name.isEmpty {
            inputPitcherButton.padding()
        } else {
            drawPitcherCard(for: game.currentPitcher)
        }
    }
    @ViewBuilder
    var inputBatterSection: some View {
        if game.top {
            if game.awayBattingOrder.count != 9 {
                currentBatterInput
            } else {
                drawBatterCard(for: game.currentBatter)
            }
        } else {
            if game.homeBattingOrder.count != 9 {
                currentBatterInput
            } else {
                drawBatterCard(for: game.currentBatter)
            }
        }
    }
    var inputPitcherButton: some View {
        Button("Input Pitcher") {
            withAnimation {
                game.inputtingPitcher = true
            }
        }
    }
    
    var lineupButtons: some View {
        HStack {
            NavigationLink(destination: LineupView(battingOrder: game.computedHomeBattingOrder, pitcher: game.homePitcher, team: game.homeTeam.name)) {
                Text("Lineup")
            }
            Spacer()
            NavigationLink(destination: LineupView(battingOrder: game.computedAwayBattingOrder, pitcher: game.awayPitcher, team: game.awayTeam.name)) {
                Text("Lineup")
            }
        }
    }
    
    var inputResultButton: some View {
        Button("Input Result") { withAnimation { game.inputtingResult = true } }
            .disabled(game.currentBatter.name == "" || game.currentBatter.defensivePositionThisGame == "" || game.currentBatter.defensivePositionThisGame == "Defensive Position")
    }
    
    var currentBatterInput: some View {
        let defensivePositions = game.top ? game.awayDefensivePositionsRemaining : game.homeDefensivePositionsRemaining
        return HStack {
            TextField("Current Batter", text: $game.currentBatter.name)
                .autocorrectionDisabled()
            if game.inputtingPinchHitter {
                Text(game.currentBatter.defensivePositionThisGame)
            } else {
                Picker("Position", selection: $game.currentBatter.defensivePositionThisGame) {
                    ForEach(defensivePositions, id: \.self) { position in
                        Text(position)
                    }
                }
            }
        }.padding()
    }
    
    var homeButton: some View {
        NavigationLink(destination: HomeView()) {
            Image(systemName: "house")
        }
    }
    
    func drawPitcherCard(for player: MLBPlayer) -> some View {
        HStack {
            VStack(alignment: .leading) {
                NavigationLink(destination: PlayerDetailView(player: player)) {
                    Text("\(player.name) • \(player.defensivePositionThisGame)")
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
                    Text("\(player.name) • \(player.defensivePositionThisGame)")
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
                    func replaceBatter(in battingOrder: [MLBPlayer], for player: MLBPlayer) -> [MLBPlayer] {
                            var updatedBattingOrder = battingOrder
                            let oldBatter = game.currentBatter
                            if let oldBatterIndex = updatedBattingOrder.firstIndex(of: player) {
                                updatedBattingOrder.remove(at: oldBatterIndex)
                                game.currentBatter.positionInBattingOrderThisGame = oldBatter.positionInBattingOrderThisGame
                                game.currentBatter.defensivePositionThisGame = oldBatter.defensivePositionThisGame
                                game.currentBatter.name = ""
                                game.inputtingPinchHitter = true
                                game.pinchHitterSpotToBeReplaced = oldBatter.positionInBattingOrderThisGame
                            }
                            return updatedBattingOrder
                        }
                    if game.top {
                        game.awayBattingOrder = replaceBatter(in: game.awayBattingOrder, for: player)
                    } else {
                        game.homeBattingOrder = replaceBatter(in: game.homeBattingOrder, for: player)
                    }
                }
            }
        }.padding()
    }
}
