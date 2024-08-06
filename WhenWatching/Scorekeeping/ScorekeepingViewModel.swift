//
//  ScorekeepingViewModel.swift
//  WhenWatching
//
//  Created by James . on 7/12/24.
//

import Foundation
import SwiftData
import SwiftUI

class ScorekeepingViewModel: ObservableObject {
    @Published var inputtingPitcher = false
    @Published var inputtingPinchHitter = (false, 0)
    
    @Published var currentBatter = MLBPlayer()
    
    var currentPitcher: MLBPlayer {
        return top ? homePitcher : awayPitcher
    }
    @Published var homePitcher = MLBPlayer()
    @Published var awayPitcher = MLBPlayer()

    @Published var homeBattingOrder = [MLBPlayer]()
    private var homeBatterNumber = 0
    @Published var homeDefensivePositionsRemaining = MLBDefensivePositions
    
    @Published var awayBattingOrder = [MLBPlayer]()
    private var awayBatterNumber = 0
    
    @Published var awayDefensivePositionsRemaining = MLBDefensivePositions
    @Published var homeTeam = ""
    @Published var awayTeam = ""
    
    @Published var homeScore = 0
    @Published var awayScore = 0
    
    @Published var gameStarted = false
    
    @Published var inning = 1

    @Published var top = true
    
    @Published var outs = 0 {
        didSet {
            if outs >= 3 {
                handleInningChange()
            }
        }
    }
    private func handleInningChange() {
        if !top {
            inning += 1
        }
        top.toggle()
        outs = 0
    }

    func continueBattingOrder(top: Bool) {
        let battingOrder = top ? awayBattingOrder : homeBattingOrder
        updateDefensivePositions(top: top, battingOrder: battingOrder)
        
        if battingOrder.count == 9 {
            if top {
                currentBatter = awayBattingOrder[awayBatterNumber % 9]
                awayBatterNumber = (awayBatterNumber + 1) % 9
            } else {
                currentBatter = homeBattingOrder[homeBatterNumber % 9]
                homeBatterNumber = (homeBatterNumber + 1) % 9
            }
        } else {
            currentBatter = MLBPlayer()
        }
    }
    
    func updateDefensivePositions(top: Bool, battingOrder: [MLBPlayer]) {
        var defensivePositions = top ? awayDefensivePositionsRemaining : homeDefensivePositionsRemaining

        for batter in battingOrder {
            if let index = defensivePositions.firstIndex(of: batter.position) {
                defensivePositions.remove(at: index)
            }
        }
        
        if top { awayDefensivePositionsRemaining = defensivePositions }
        else { homeDefensivePositionsRemaining = defensivePositions }
    }
    
    var game = MLBGame()
    
    func finalizeGame(game: MLBGame) {
        game.innings = inning
        game.homeTeam = TeamResult(name: homeTeam, runs: homeScore)
        game.awayTeam = TeamResult(name: awayTeam, runs: awayScore)
    }
    
    // MARK: ResultInputViewModel
    
    @Published var pressedButtons = [InputButton]()
    
    @Published var inputtingResult = false {
        willSet {
            if newValue == true {
                pressedButtons = []
                reachedOnError = false
                strikeout = false
                sacrificeFly = false
                walk = false
                hitByPitch = false
                fieldedOut = false
                single = false
                double = false
                triple = false
                homerun = false
                RBIs = 0
            }
        }
    }
    
    @Published var reachedOnError = false
    @Published var strikeout = false
    @Published var sacrificeFly = false
    @Published var walk = false
    @Published var hitByPitch = false
    @Published var fieldedOut = false
    @Published var single = false
    @Published var double = false
    @Published var triple = false
    @Published var homerun = false
    @Published var RBIs: Double = 0
    
    var outsCheck: Int {
        if strikeout || sacrificeFly || fieldedOut {
            return 1
        } else {
            return 0
        }
    }
    
    var bases: Int {
        if single { return 1 }
        else if double { return 2 }
        else if triple { return 3 }
        else if homerun { return 4 }
        else { return 0 }
    }
}

/*
 Batting Outcomes
 1B: Single
 2B: Double
 3B: Triple
 HR: Home Run
 BB: Base on Balls (Walk)
 HBP: Hit By Pitch
 SO: Strikeout
 ROE: Reached on Error
 SB: Stolen Base
 RBI: Runs Batted In
 R: Runs Scored
 */
