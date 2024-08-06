//
//  WhenWatchingModel.swift
//  WhenWatching
//
//  Created by James . on 7/7/24.
//

import Foundation
import SwiftData
import SwiftUI

@Model
class MLBPlayer {
    var name: String
    var team: String
    var position: String
    @Relationship var atBats = [AtBat]()
    @Relationship var inningsPitched = [InningPitched]()
    
    var isPitcher: Bool {
        return position == "SP" || position == "RP" || position == "CP"
    }
    
    init(name: String, team: String, position: String, atBats: [AtBat] = []) {
        self.name = name
        self.team = team
        self.position = position
        self.atBats = atBats
        self.atBatsThisGame = atBats // FOR WHEN A NEW PLAYER IS INITIALIZED USING THE SUBMIT BUTTON IN RESULTINPUTVIEW
    }
    
    init(name: String, team: String, position: String, inningsPitched: [InningPitched]) {
        self.name = name
        self.team = team
        self.position = position
        self.inningsPitched = inningsPitched
    }
    
    init() {
        self.name = ""
        self.position = ""
        self.team = ""
    }
    
    @Relationship var atBatsThisGame = [AtBat]()
    
    var hits: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.bases != 0 }.count
    }
    
    var walks: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.walk }.count
    }
    
    var sacrificeFlies: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.sacrificeFly }.count
    }
    
    var HBPs: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.hitByPitch }.count
    }
    
    var RBIs: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.reduce(0) { $0 + $1.RBIs }
    }
    
    var doubles: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.bases == 2 }.count
    }
    
    var triples: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.bases == 3 }.count
    }
    
    var HRs: Int {
        if atBats.count == 0 {
            return 0
        }
        return atBats.filter { $0.bases == 4 }.count
    }
    
    var battingAverage: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(hits / atBats.count)
    }
    
    var obp: Float {
        if atBats.count == 0 {
            return 0
        }
        let timesOnBase = hits + walks + HBPs
        let opportunities = atBats.count + walks + HBPs + sacrificeFlies
        return Float(timesOnBase) / Float(opportunities)
    }
    
    var slg: Float {
        if atBats.count == 0 {
            return 0
        }
        let singles = atBats.filter { $0.bases == 1 }.count
        return Float((singles + (doubles * 2) + (triples * 3) + (HRs * 4)) / atBats.count)
    }
    
    var ops: Float {
        return obp + slg
    }
    
    var era: Float {
        if inningsPitched.count == 0 {
            return 0
        }
        let totalER = inningsPitched.reduce(0) { $0 + $1.earnedRunsAllowed }
        return 9 * Float(totalER) / Float(inningsPitched.count)
    }
    
    var whip: Float {
        if inningsPitched.count == 0 {
            return 0
        }
        var wh = 0
        for inning in inningsPitched {
            wh += inning.hitsAllowed
            wh += inning.walksAllowed
        }
        return Float(wh) / Float(inningsPitched.count)
    }
    
    var strikeouts: Int {
        if inningsPitched.count == 0 {
            return 0
        }
        return inningsPitched.reduce(0) { $0 + $1.strikeouts }
    }
    
    @Relationship func makeBatterLine(atBats: [AtBat]) -> String {
        var lineHits = 0
        var lineAtBats = atBats.count
        var batterLine = "\(lineHits)/\(lineAtBats)"
        for atBat in atBats {
            if atBat.bases > 0 {
                lineHits += 1
                switch atBat.bases {
                case 2: batterLine += ", 2B"
                case 3: batterLine += ", 3B"
                case 4: batterLine += ", HR"
                default: continue
                }
            }
            if atBat.walk {
                lineAtBats -= 1
                batterLine += ", BB"
            } else if atBat.hitByPitch {
                lineAtBats -= 1
                batterLine += ", HBP"
            } else if atBat.strikeout {
                batterLine += ", SO"
            } else if atBat.sacrificeFly {
                lineAtBats -= 1
            }
        }
        return batterLine
    }
}

@Model
class AtBat {
    var bases: Int
    var RBIs: Int
    var strikeout: Bool
    var walk: Bool
    var hitByPitch: Bool
    var reachOnError: Bool
    var sacrificeFly: Bool
    
    var MLBPlayer: MLBPlayer?
    
    init(bases: Int, strikeout: Bool, walk: Bool, hitByPitch: Bool, reachOnError: Bool , sacrificeFly: Bool, RBIs: Int) {
        self.bases = bases
        self.strikeout = strikeout
        self.walk = walk
        self.hitByPitch = hitByPitch
        self.reachOnError = reachOnError
        self.sacrificeFly = sacrificeFly
        self.RBIs = RBIs
    }
    
    init() {
        self.bases = 0
        self.strikeout = false
        self.walk = false
        self.hitByPitch = false
        self.reachOnError = false
        self.sacrificeFly = false
        self.RBIs = 0
    }
}

@Model
class InningPitched {
    var battersFaced: [BatterFaced]
    let outsMade = 3 // If not equal to 3, credit pitcher with a fraction or two of an inning. Make sure to handle the decimal after IP only being 1, 2, or 3 (can't be something like 84.6 IP)
    
    var earnedRunsAllowed: Int { // maybe we need early exit for all of these stats too. if battersfaced.count == 0 dont bother
        return battersFaced.reduce(0) { $0 + $1.earnedRunsAllowed }
    }
    var hitsAllowed: Int {
        return battersFaced.filter { $0.basesAllowed != 0 }.count
    }
    var walksAllowed: Int {
        return battersFaced.filter { $0.walked }.count
    }
    var strikeouts: Int {
        return battersFaced.filter { $0.strikeout }.count
    }
    
    init(battersFaced: [BatterFaced]) {
        self.battersFaced = battersFaced
    }
}

@Model
class BatterFaced {
    var basesAllowed = 0
    var strikeout = false
    var walked = false
    var hitByPitch = false
    var earnedRunsAllowed = 0 // Runs that are scored by batters who did not REACH base on an error/passed ball
    
    init(basesAllowed: Int = 0, strikeout: Bool = false, walked: Bool = false, hitByPitch: Bool = false, earnedRunsAllowed: Int = 0) {
        self.basesAllowed = basesAllowed
        self.strikeout = strikeout
        self.walked = walked
        self.hitByPitch = hitByPitch
        self.earnedRunsAllowed = earnedRunsAllowed
    }
}

@Model
class MLBGame: ObservableObject {
    var homeTeam: TeamResult
    var awayTeam: TeamResult
    
    var winningTeam: TeamResult {
        if homeTeam.runs > awayTeam.runs {
            return homeTeam
        } else {
            return awayTeam
        }
    }
    var losingTeam: TeamResult {
        if homeTeam == winningTeam {
            return awayTeam
        } else {
            return homeTeam
        }
    }
    
    var homePlayers: [MLBPlayer]
    var homePlayersBattingLines: [String] // also could just manually insert batting lines in finalizeGame
    
    var awayPlayers: [MLBPlayer]
    var awayPlayersBattingLines: [String]
    
    var innings: Int
    
    init(homeTeam: TeamResult, awayTeam: TeamResult, homePlayers: [MLBPlayer], awayPlayers: [MLBPlayer], innings: Int) {
        self.homeTeam = homeTeam
        self.awayTeam = awayTeam
        self.homePlayers = homePlayers
        self.awayPlayers = awayPlayers
        self.innings = innings
        
        self.homePlayersBattingLines = {
            var battingLines = [String]()
            homePlayers.forEach { battingLines.append($0.makeBatterLine(atBats: $0.atBatsThisGame)) }
            return battingLines
        }()
        
        self.awayPlayersBattingLines = {
            var battingLines = [String]()
            awayPlayers.forEach { battingLines.append($0.makeBatterLine(atBats: $0.atBatsThisGame)) }
            return battingLines
        }()
    }
    
    init() {
        self.homeTeam = TeamResult()
        self.awayTeam = TeamResult()
        self.homePlayers = []
        self.awayPlayers = []
        self.innings = 0
        self.homePlayersBattingLines = []
        self.awayPlayersBattingLines = []
    }
}

struct TeamResult: Codable, Equatable {
    var name: String
    var runs: Int
    
    init() {
        self.name = ""
        self.runs = 0
    }
    
    init(name: String, runs: Int) {
        self.name = name
        self.runs = runs
    }
}
