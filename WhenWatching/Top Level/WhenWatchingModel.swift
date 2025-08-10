import Foundation
import SwiftData
import SwiftUI

@Model
class MLBGame: ObservableObject, Codable {
    var homeTeam = TeamResult()
    var awayTeam = TeamResult()
    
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
    
    var homePlayersBattingLines: [String] {
        var battingLines = [String]()
        homeBattingOrder.forEach { battingLines.append($0.makeBatterLine(atBats: $0.atBatsThisGame)) }
        return battingLines
    }
    
    var awayPlayersBattingLines: [String] {
        var battingLines = [String]()
        awayBattingOrder.forEach { battingLines.append($0.makeBatterLine(atBats: $0.atBatsThisGame)) }
        return battingLines
    }
    
    @Transient @Published var inputtingPitcher = false
    
    @Transient @Published var inputtingPinchHitter = false
    @Transient @Published var pinchHitterSpotToBeReplaced = 0
    
    @Relationship var currentBatter: MLBPlayer
    @Relationship var currentPitcher: MLBPlayer {
        return top ? homePitcher : awayPitcher
    }
    @Relationship var homePitcher: MLBPlayer
    @Relationship var awayPitcher: MLBPlayer

    @Relationship var homeBattingOrder: [MLBPlayer]
    var computedHomeBattingOrder: [MLBPlayer] {
        return homeBattingOrder.sorted { $0.positionInBattingOrderThisGame < $1.positionInBattingOrderThisGame }
    }
    var homeBatterNumber = 0
    var homeDefensivePositionsRemaining = MLBDefensivePositions
    
    @Relationship var awayBattingOrder: [MLBPlayer]
    var computedAwayBattingOrder: [MLBPlayer] {
        return awayBattingOrder.sorted { $0.positionInBattingOrderThisGame < $1.positionInBattingOrderThisGame }
    }
    var awayBatterNumber = 0
    var awayDefensivePositionsRemaining = MLBDefensivePositions
    
    init() {
        currentBatter = MLBPlayer()
        homePitcher = MLBPlayer()
        awayPitcher = MLBPlayer()
        homeBattingOrder = []
        awayBattingOrder = []
        currentAtBat = AtBat()
        
        homePlayerData = []
        awayPlayerData = []
    }
    
    var gameStarted = false
    
    var inning = 1

    var top = true
    
    var outs = 0
    
    func handleInningChange() {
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
                currentBatter = computedAwayBattingOrder[awayBatterNumber % 9]
                awayBatterNumber = (awayBatterNumber + 1) % 9
            } else {
                currentBatter = computedHomeBattingOrder[homeBatterNumber % 9]
                homeBatterNumber = (homeBatterNumber + 1) % 9
            }
        } else {
            currentBatter = MLBPlayer()
        }
    }
    
    func updateDefensivePositions(top: Bool, battingOrder: [MLBPlayer]) {
        var defensivePositions = top ? awayDefensivePositionsRemaining : homeDefensivePositionsRemaining

        for batter in battingOrder {
            if let index = defensivePositions.firstIndex(of: batter.defensivePositionThisGame) {
                defensivePositions.remove(at: index)
            }
        }
        
        if top { awayDefensivePositionsRemaining = defensivePositions }
        else { homeDefensivePositionsRemaining = defensivePositions }
    }
    
    
    var homePlayerData: [MLBPlayerThisGame]
    var awayPlayerData: [MLBPlayerThisGame]
    
    func saveGameData() {
        if homePlayerData.isEmpty && awayPlayerData.isEmpty {
            homePlayerData = computedHomeBattingOrder.map { MLBPlayerThisGame(from: $0) }
            awayPlayerData = computedAwayBattingOrder.map { MLBPlayerThisGame(from: $0) }
        } else {
            for player in homeBattingOrder {
                if let index = homePlayerData.firstIndex(where: { $0.id == player.id }) {
                    homePlayerData[index] = MLBPlayerThisGame(from: player)
                }
            }
        }
    }
    
    let dateInitialized = Date()
    
    // MARK: ResultInputViewModel
    
    @Relationship @Transient @Published var pressedButtons = [InputButton]()
    
    @Transient @Published var inputtingResult = false {
        willSet {
            if newValue == true {
                pressedButtons = []
                currentAtBat = AtBat()
            }
        }
    }
    
    var currentAtBat: AtBat
    
    var outsCheck: Int {
        if currentAtBat.strikeout || currentAtBat.sacrificeFly || currentAtBat.fieldedOut {
            return 1
        } else {
            return 0
        }
    }
    
    enum CodingKeys: String, CodingKey {
            case homeTeam, awayTeam, homeBatterNumber, awayBatterNumber, gameStarted, inning, top, outs,
                 homePlayerData, awayPlayerData, currentAtBat, homeDefensivePositionsRemaining, awayDefensivePositionsRemaining
        }

        required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            homeTeam = try container.decode(TeamResult.self, forKey: .homeTeam)
            awayTeam = try container.decode(TeamResult.self, forKey: .awayTeam)
            homeBatterNumber = try container.decode(Int.self, forKey: .homeBatterNumber)
            awayBatterNumber = try container.decode(Int.self, forKey: .awayBatterNumber)
            gameStarted = try container.decode(Bool.self, forKey: .gameStarted)
            inning = try container.decode(Int.self, forKey: .inning)
            top = try container.decode(Bool.self, forKey: .top)
            outs = try container.decode(Int.self, forKey: .outs)
            homePlayerData = try container.decode([MLBPlayerThisGame].self, forKey: .homePlayerData)
            awayPlayerData = try container.decode([MLBPlayerThisGame].self, forKey: .awayPlayerData)
            currentAtBat = try container.decode(AtBat.self, forKey: .currentAtBat)
            homeDefensivePositionsRemaining = try container.decode([String].self, forKey: .homeDefensivePositionsRemaining)
            awayDefensivePositionsRemaining = try container.decode([String].self, forKey: .awayDefensivePositionsRemaining)
            // Initialize non-codable properties
            currentBatter = MLBPlayer()
            homePitcher = MLBPlayer()
            awayPitcher = MLBPlayer()
            homeBattingOrder = []
            awayBattingOrder = []
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(homeTeam, forKey: .homeTeam)
            try container.encode(awayTeam, forKey: .awayTeam)
            try container.encode(homeBatterNumber, forKey: .homeBatterNumber)
            try container.encode(awayBatterNumber, forKey: .awayBatterNumber)
            try container.encode(gameStarted, forKey: .gameStarted)
            try container.encode(inning, forKey: .inning)
            try container.encode(top, forKey: .top)
            try container.encode(outs, forKey: .outs)
            try container.encode(homePlayerData, forKey: .homePlayerData)
            try container.encode(awayPlayerData, forKey: .awayPlayerData)
            try container.encode(currentAtBat, forKey: .currentAtBat)
            try container.encode(homeDefensivePositionsRemaining, forKey: .homeDefensivePositionsRemaining)
            try container.encode(awayDefensivePositionsRemaining, forKey: .awayDefensivePositionsRemaining)
        }
}

@Model
class MLBPlayer: Codable, Identifiable, ObservableObject, BaseballPlayer {
    var name: String
    var team: String
    var positions = [String]()
    @Relationship var atBats = [AtBat]()
    @Relationship var inningsPitched = [InningPitched]()
    
    var isPitcher: Bool {
        return defensivePositionThisGame == "SP" || defensivePositionThisGame == "RP" || defensivePositionThisGame == "CP"
    }
    
    init(name: String, team: String, position: String, atBats: [AtBat] = []) {
        self.name = name
        self.team = team
        self.defensivePositionThisGame = position
        self.atBats = atBats
        self.atBatsThisGame = atBats // FOR WHEN A NEW PLAYER IS INITIALIZED USING THE SUBMIT BUTTON IN RESULTINPUTVIEW
    }
    
    init(name: String, team: String, position: String, inningsPitched: [InningPitched]) {
        self.name = name
        self.team = team
        self.defensivePositionThisGame = position
        self.inningsPitched = inningsPitched
    }
    
    init(playerThisGame: MLBPlayerThisGame) {
        self.name = playerThisGame.name
        self.positions = [playerThisGame.defensivePositionThisGame]
        self.defensivePositionThisGame = playerThisGame.defensivePositionThisGame
        self.team = playerThisGame.team
        self.atBats = playerThisGame.atBatsThisGame
    }
    
    init() {
        self.name = ""
        self.team = ""
    }
    
    @Relationship var atBatsThisGame = [AtBat]()
    @Relationship var inningsPitchedThisGame = [InningPitched]()
    var positionInBattingOrderThisGame = 0 // this property is needed because of some weird swiftdata error where the battingorder arrays are always randomized
    var defensivePositionThisGame = "" 
    
    var hits: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.bases != 0 }.count)
    }
    
    var walks: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.walk }.count)
    }
    
    var sacrificeFlies: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.sacrificeFly }.count)
    }
    
    var HBPs: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.hitByPitch }.count)
    }
    
    var RBIs: Float {
        if atBats.count == 0 {
            return 0
        }
        return atBats.reduce(0) { $0 + $1.RBIs }
    }
    
    var singles: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.bases == 1 }.count)
    }
    
    var doubles: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.bases == 2 }.count)
    }
    
    var triples: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.bases == 3 }.count)
    }
    
    var HRs: Float {
        if atBats.count == 0 {
            return 0
        }
        return Float(atBats.filter { $0.bases == 4 }.count)
    }
    
    var battingAverage: Float {
        if atBats.count == 0 {
            return 0
        }
        return customRound(hits / Float(atBats.count), places: 3)
    }
    
    var obp: Float {
        if atBats.count == 0 {
            return 0
        }
        let timesOnBase = hits + walks + HBPs
        let opportunities = Float(atBats.count) + walks + HBPs + sacrificeFlies
        return customRound(Float(timesOnBase) / Float(opportunities), places: 3)
    }
    
    var slg: Float {
        if atBats.count == 0 {
            return 0
        }
        return customRound((singles + (doubles * 2) + (triples * 3) + (HRs * 4)) / Float(atBats.count), places: 3)
    }
    
    var ops: Float {
        return customRound(obp + slg, places: 3)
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
    
    var id = UUID()
    
    enum CodingKeys: String, CodingKey {
        case name, team, positions, atBats, inningsPitched, atBatsThisGame, inningsPitchedThisGame, positionInBattingOrderThisGame, defensivePositionThisGame, id
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        team = try container.decode(String.self, forKey: .team)
        positions = try container.decode([String].self, forKey: .positions)
        atBats = try container.decode([AtBat].self, forKey: .atBats)
        inningsPitched = try container.decode([InningPitched].self, forKey: .inningsPitched)
        atBatsThisGame = try container.decode([AtBat].self, forKey: .atBatsThisGame)
        inningsPitchedThisGame = try container.decode([InningPitched].self, forKey: .inningsPitchedThisGame)
        positionInBattingOrderThisGame = try container.decode(Int.self, forKey: .positionInBattingOrderThisGame)
        // Use default value if the key is missing
        defensivePositionThisGame = try container.decodeIfPresent(String.self, forKey: .defensivePositionThisGame) ?? ""
        id = try container.decode(UUID.self, forKey: .id)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(team, forKey: .team)
        try container.encode(positions, forKey: .positions)
        try container.encode(atBats, forKey: .atBats)
        try container.encode(inningsPitched, forKey: .inningsPitched)
        try container.encode(atBatsThisGame, forKey: .atBatsThisGame)
        try container.encode(inningsPitchedThisGame, forKey: .inningsPitchedThisGame)
        try container.encode(positionInBattingOrderThisGame, forKey: .positionInBattingOrderThisGame)
        try container.encode(defensivePositionThisGame, forKey: .defensivePositionThisGame)
        try container.encode(id, forKey: .id)
    }
}

@Model
class AtBat: Codable {
    var bases: Int {
        if single { return 1 }
        else if double { return 2 }
        else if triple { return 3 }
        else if homerun { return 4 }
        else { return 0 }
    }
    
    var RBIs: Float
    var strikeout: Bool
    var walk: Bool
    var hitByPitch: Bool
    var reachedOnError: Bool
    var sacrificeFly: Bool
    var fieldedOut: Bool
    var single: Bool
    var double: Bool
    var triple: Bool
    var homerun: Bool
    
    init(strikeout: Bool, walk: Bool, hitByPitch: Bool, reachedOnError: Bool, sacrificeFly: Bool, RBIs: Float, fieldedOut: Bool, single: Bool, double: Bool, triple: Bool, homerun: Bool) {
        self.strikeout = strikeout
        self.walk = walk
        self.hitByPitch = hitByPitch
        self.reachedOnError = reachedOnError
        self.sacrificeFly = sacrificeFly
        self.RBIs = RBIs
        self.fieldedOut = fieldedOut
        self.single = single
        self.double = double
        self.triple = triple
        self.homerun = homerun
    }
    
    init() {
        self.strikeout = false
        self.walk = false
        self.hitByPitch = false
        self.reachedOnError = false
        self.sacrificeFly = false
        self.RBIs = 0
        self.fieldedOut = false
        self.single = false
        self.double = false
        self.triple = false
        self.homerun = false
    }
    
    enum CodingKeys: String, CodingKey {
        case RBIs, strikeout, walk, hitByPitch, reachedOnError, sacrificeFly, fieldedOut, single, double, triple, homerun
    }
   
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        RBIs = try container.decode(Float.self, forKey: .RBIs)
        strikeout = try container.decode(Bool.self, forKey: .strikeout)
        walk = try container.decode(Bool.self, forKey: .walk)
        hitByPitch = try container.decode(Bool.self, forKey: .hitByPitch)
        reachedOnError = try container.decode(Bool.self, forKey: .reachedOnError)
        sacrificeFly = try container.decode(Bool.self, forKey: .sacrificeFly)
        fieldedOut = try container.decode(Bool.self, forKey: .fieldedOut)
        single = try container.decode(Bool.self, forKey: .single)
        double = try container.decode(Bool.self, forKey: .double)
        triple = try container.decode(Bool.self, forKey: .triple)
        homerun = try container.decode(Bool.self, forKey: .homerun)
    }
   
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(RBIs, forKey: .RBIs)
        try container.encode(strikeout, forKey: .strikeout)
        try container.encode(walk, forKey: .walk)
        try container.encode(hitByPitch, forKey: .hitByPitch)
        try container.encode(reachedOnError, forKey: .reachedOnError)
        try container.encode(sacrificeFly, forKey: .sacrificeFly)
        try container.encode(fieldedOut, forKey: .fieldedOut)
        try container.encode(single, forKey: .single)
        try container.encode(double, forKey: .double)
        try container.encode(triple, forKey: .triple)
        try container.encode(homerun, forKey: .homerun)
    }
}

@Model
class InningPitched: Codable {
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
    
    enum CodingKeys: String, CodingKey {
            case battersFaced, outsMade
        }
        
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        battersFaced = try container.decode([BatterFaced].self, forKey: .battersFaced)
        // outsMade is a constant and doesn't need to be decoded.
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(battersFaced, forKey: .battersFaced)
        // outsMade is a constant and doesn't need to be encoded.
    }
}

@Model
class BatterFaced: Codable {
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
    
    enum CodingKeys: String, CodingKey {
        case basesAllowed, strikeout, walked, hitByPitch, earnedRunsAllowed
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        basesAllowed = try container.decode(Int.self, forKey: .basesAllowed)
        strikeout = try container.decode(Bool.self, forKey: .strikeout)
        walked = try container.decode(Bool.self, forKey: .walked)
        hitByPitch = try container.decode(Bool.self, forKey: .hitByPitch)
        earnedRunsAllowed = try container.decode(Int.self, forKey: .earnedRunsAllowed)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(basesAllowed, forKey: .basesAllowed)
        try container.encode(strikeout, forKey: .strikeout)
        try container.encode(walked, forKey: .walked)
        try container.encode(hitByPitch, forKey: .hitByPitch)
        try container.encode(earnedRunsAllowed, forKey: .earnedRunsAllowed)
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

struct MLBPlayerThisGame: Hashable, Codable, BaseballPlayer {
    var name: String
    var team: String
    var defensivePositionThisGame: String
    var atBatsThisGame = [AtBat]()
    var inningsPitched = [InningPitched]()
    var id: UUID
    
    init(from player: MLBPlayer) {
        self.name = player.name
        self.team = player.team
        self.defensivePositionThisGame = player.defensivePositionThisGame
        self.atBatsThisGame = player.atBatsThisGame
        self.inningsPitched = player.inningsPitchedThisGame
        self.id = player.id
    }
}

protocol BaseballPlayer {
    var name: String { get set }
    var team: String { get set }
    var defensivePositionThisGame: String { get set }
    var atBatsThisGame: [AtBat] { get set }
    var inningsPitched: [InningPitched] { get set }
}
