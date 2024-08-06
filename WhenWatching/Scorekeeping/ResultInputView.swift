//
//  ResultInputView.swift
//  WhenWatching
//
//  Created by James . on 7/12/24.
//

import SwiftUI
import SwiftData

struct ResultInputView: View {
    @Query var knownPlayers: [MLBPlayer]
    @Environment(\.modelContext) var modelContext
    
    @ObservedObject var viewModel: ScorekeepingViewModel
    
    var body: some View {
        if viewModel.inputtingResult {
            ZStack {
                resultInputShadow
                overlayBackground
                VStack {
                    inputButtons
                    RBISlider
                    submitButton
                }
            }
        }
    }
    
    var resultInputShadow: some View {
        overlayShadow
            .onTapGesture {
                withAnimation {
                    viewModel.inputtingResult = false
                }
            }
    }
    
    var submitButton: some View {
        Button("Submit") {
            updateScoreboard(outs: viewModel.outsCheck, runs: Int(viewModel.RBIs))
            let atBatToBeSubmitted = AtBat(bases: viewModel.bases, strikeout: viewModel.strikeout, walk: viewModel.walk, hitByPitch: viewModel.hitByPitch, reachOnError: viewModel.reachedOnError, sacrificeFly: viewModel.sacrificeFly, RBIs: Int(viewModel.RBIs))
            
            if viewModel.inputtingPinchHitter.0 {
                if let index = knownPlayers.firstIndex(where: { cleanText($0.name) == cleanText(viewModel.currentBatter.name) }) {
                    knownPlayers[index].atBats.append(atBatToBeSubmitted)
                    knownPlayers[index].atBatsThisGame.append(atBatToBeSubmitted)
                    updateBattingOrder(with: knownPlayers[index], top: viewModel.top, position: viewModel.inputtingPinchHitter.1)
                } else {
                    let newPlayer = MLBPlayer(name: viewModel.currentBatter.name, team: viewModel.currentBatter.team, position: viewModel.currentBatter.position, atBats: [atBatToBeSubmitted])
                    modelContext.insert(newPlayer)
                    updateBattingOrder(with: newPlayer, top: viewModel.top, position: viewModel.inputtingPinchHitter.1)
                }
                viewModel.inputtingPinchHitter.0 = false
            }
            
            func updateKnownPlayer(with player: MLBPlayer) {
                player.atBats.append(atBatToBeSubmitted)
                player.atBatsThisGame.append(atBatToBeSubmitted)
                updateBattingOrder(with: player, top: viewModel.top)
            }
            func addNewPlayer() {
                let newPlayer = MLBPlayer(name: viewModel.currentBatter.name, team: viewModel.currentBatter.team, position: viewModel.currentBatter.position, atBats: [atBatToBeSubmitted])
                modelContext.insert(newPlayer)
                updateBattingOrder(with: newPlayer, top: viewModel.top)
            }
            
            if let index = knownPlayers.firstIndex(where: { cleanText($0.name) == cleanText(viewModel.currentBatter.name) }) {
                updateKnownPlayer(with: knownPlayers[index])
            } else {
                addNewPlayer()
            }
            
            viewModel.continueBattingOrder(top: viewModel.top)
            
            withAnimation { viewModel.inputtingResult = false }
        }
        .padding()
        .disabled((viewModel.homerun || viewModel.sacrificeFly) && viewModel.RBIs == 0)
        .disabled(!viewModel.reachedOnError && !viewModel.strikeout && !viewModel.sacrificeFly && !viewModel.fieldedOut && !viewModel.walk && !viewModel.hitByPitch && !viewModel.single && !viewModel.double && !viewModel.triple && !viewModel.homerun)
    }
    
    func updateBattingOrder(with player: MLBPlayer, top: Bool, position: Int? = nil) {
        if top {
            if viewModel.awayBattingOrder.count < 9 && !viewModel.awayBattingOrder.contains(player) {
                if viewModel.inputtingPinchHitter.0 {
                    viewModel.awayBattingOrder.insert(player, at: viewModel.inputtingPinchHitter.1)
                } else {
                    viewModel.awayBattingOrder.append(player)
                }
            }
            viewModel.game.awayPlayers.append(player)
        } else {
            if viewModel.inputtingPinchHitter.0 {
                viewModel.homeBattingOrder.insert(player, at: viewModel.inputtingPinchHitter.1)
            } else {
                viewModel.homeBattingOrder.append(player)
            }
            viewModel.game.homePlayers.append(player)
        }
    }
    
    var inputButtons: some View {
        VStack {
            HStack {
                InputButton(text: "Single", color: .green, isToggled: $viewModel.single, viewModel: viewModel)
                InputButton(text: "Double", color: .green, isToggled: $viewModel.double, viewModel: viewModel)
                InputButton(text: "Triple", color: .green, isToggled: $viewModel.triple, viewModel: viewModel)
                InputButton(text: "Home Run", color: .green, isToggled: $viewModel.homerun, viewModel: viewModel)
            }
            HStack {
                InputButton(text: "Strikeout", color: .red, isToggled: $viewModel.strikeout, viewModel: viewModel)
                InputButton(text: "Fielded Out", color: .red, isToggled: $viewModel.fieldedOut, viewModel: viewModel)
                InputButton(text: "Sac Fly", color: .red, isToggled: $viewModel.sacrificeFly, viewModel: viewModel)
                // sac bunt?
            }
            HStack {
                InputButton(text: "Walk", color: .white, isToggled: $viewModel.walk, viewModel: viewModel)
                InputButton(text: "HBP", color: .white, isToggled: $viewModel.hitByPitch, viewModel: viewModel)
            }
            HStack {
                InputButton(text: "Reached on Error", color: .white, isToggled: $viewModel.reachedOnError, viewModel: viewModel)
            }
        }
    }
    
    var RBISlider: some View {
        VStack {
            Slider(value: $viewModel.RBIs, in: 0...4, step: 1)
                .aspectRatio(7/8, contentMode: .fit)
            Text("RBIs: \(Int(viewModel.RBIs))").font(.caption)
        }
    }
    
    func updateScoreboard(outs: Int, runs: Int) {
        viewModel.outs += outs
        if viewModel.top {
            viewModel.awayScore += runs
        } else {
            viewModel.homeScore += runs
        }
    }
    
    
}

struct InputButton: View, Identifiable {
    var text: String
    var color: Color
    
    @Binding var isToggled: Bool
    @State var isHighlighted = false
    
    @ObservedObject var viewModel: ScorekeepingViewModel
    
    var body: some View {
        Button(action: {
            isToggled.toggle()
            isHighlighted.toggle()
            viewModel.pressedButtons.forEach { if $0.text != self.text { $0.isHighlighted = false; $0.isToggled = false } }
            viewModel.pressedButtons.append(self)
        }, label: {
            ZStack {
                if isHighlighted {
                    Rectangle()
                        .foregroundStyle(Color.yellow)
                        .cornerRadius(5)
                }
                Rectangle()
                    .foregroundStyle(color)
                    .cornerRadius(5)
                    .padding(.all, 3)
                Text(text)
                    .padding()
                    .foregroundStyle(Color.black)
                    .font(.caption)
            }
        }).fixedSize()
    }
    
    var id = UUID()
}

#Preview {
    ResultInputView(viewModel: ScorekeepingViewModel())
}
