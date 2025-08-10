import SwiftUI
import SwiftData

struct ResultInputView: View {
    @Query var knownPlayers: [MLBPlayer]
    @Environment(\.modelContext) var modelContext
    
    @ObservedObject var game: MLBGame
    
    @State private var battingOrderSpot = 0
    
    var body: some View {
        if game.inputtingResult {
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
                    game.inputtingResult = false
                }
            }
    }
    
    var submitButton: some View {
        Button("Submit") {
            let team = game.top ? game.awayTeam.name : game.homeTeam.name
            if game.inputtingPinchHitter {
                if let index = knownPlayers.firstIndex(where: { cleanText($0.name) == cleanText(game.currentBatter.name) }) {
                    knownPlayers[index].team = team
                    updateBattingOrder(with: knownPlayers[index], top: game.top)
                    knownPlayers[index].atBats.append(game.currentAtBat)
                    knownPlayers[index].atBatsThisGame.append(game.currentAtBat)
                } else {
                    let newPlayer = MLBPlayer(name: game.currentBatter.name, team: team, position: game.currentBatter.defensivePositionThisGame, atBats: [game.currentAtBat])
                    modelContext.insert(newPlayer)
                    updateBattingOrder(with: newPlayer, top: game.top)
                    newPlayer.atBatsThisGame = [game.currentAtBat]
                }
                game.inputtingPinchHitter = false
            }
            
            func updateKnownPlayer(with player: MLBPlayer) {
                player.defensivePositionThisGame = game.currentBatter.defensivePositionThisGame
                updateBattingOrder(with: player, top: game.top)
                if !player.positions.contains(player.defensivePositionThisGame) {
                    player.positions.append(player.defensivePositionThisGame)
                }
                player.team = team
                player.atBats.append(game.currentAtBat)
                player.atBatsThisGame.append(game.currentAtBat)
            }
            func addNewPlayer() {
                let newPlayer = MLBPlayer(name: game.currentBatter.name, team: team, position: game.currentBatter.defensivePositionThisGame, atBats: [game.currentAtBat])
                modelContext.insert(newPlayer)
                updateBattingOrder(with: newPlayer, top: game.top)
                newPlayer.atBatsThisGame = [game.currentAtBat]
            }
            
            if let index = knownPlayers.firstIndex(where: { cleanText($0.name) == cleanText(game.currentBatter.name) }) {
                updateKnownPlayer(with: knownPlayers[index])
            } else {
                addNewPlayer()
            }
            
            game.continueBattingOrder(top: game.top)
            updateScoreboard(outs: game.outsCheck, runs: Int(game.currentAtBat.RBIs))
            
            withAnimation { game.inputtingResult = false }
            game.saveGameData()
        }
        .padding()
        .disabled((game.currentAtBat.homerun || game.currentAtBat.sacrificeFly) && game.currentAtBat.RBIs == 0)
        .disabled(game.currentAtBat == AtBat())
    }
    
    func updateBattingOrder(with player: MLBPlayer, top: Bool) {
        func addPlayerToBattingOrder(_ battingOrder: [MLBPlayer], isPinchHitter: Bool) -> [MLBPlayer] {
            var updatedBattingOrder = battingOrder
            if isPinchHitter || (updatedBattingOrder.count < 9 && !updatedBattingOrder.contains(player)) {
                player.atBatsThisGame = []
                if !isPinchHitter {
                    player.positionInBattingOrderThisGame = battingOrderSpot
                    battingOrderSpot += 1
                }
                updatedBattingOrder.append(player)
            }
            return updatedBattingOrder
        }
        if top {
            game.awayBattingOrder = addPlayerToBattingOrder(game.awayBattingOrder, isPinchHitter: game.inputtingPinchHitter)
        } else {
            game.homeBattingOrder = addPlayerToBattingOrder(game.homeBattingOrder, isPinchHitter: game.inputtingPinchHitter)
        }
    }
    
    var inputButtons: some View {
        VStack {
            HStack {
                InputButton(text: "Single", isToggled: $game.currentAtBat.single, game: game)
                InputButton(text: "Double", isToggled: $game.currentAtBat.double, game: game)
                InputButton(text: "Triple", isToggled: $game.currentAtBat.triple, game: game)
                InputButton(text: "Home Run", isToggled: $game.currentAtBat.homerun, game: game)
            }
            HStack {
                InputButton(text: "Strikeout", isToggled: $game.currentAtBat.strikeout, game: game)
                InputButton(text: "Fielded Out", isToggled: $game.currentAtBat.fieldedOut, game: game)
                InputButton(text: "Sac Fly", isToggled: $game.currentAtBat.sacrificeFly, game: game)
                // sac bunt?
            }
            HStack {
                InputButton(text: "Walk", isToggled: $game.currentAtBat.walk, game: game)
                InputButton(text: "HBP", isToggled: $game.currentAtBat.hitByPitch, game: game)
            }
            HStack {
                InputButton(text: "Reached on Error", isToggled: $game.currentAtBat.reachedOnError, game: game)
            }
        }
    }
    
    var RBISlider: some View {
        VStack {
            Slider(value: $game.currentAtBat.RBIs, in: 0...4, step: 1)
                .aspectRatio(7/8, contentMode: .fit)
            Text("RBIs: \(Int(game.currentAtBat.RBIs))").font(.caption)
        }
    }
    
    func updateScoreboard(outs: Int, runs: Int) {
        game.outs += outs
        if game.top {
            game.awayTeam.runs += runs
        } else {
            game.homeTeam.runs += runs
        }
        
        if game.outs >= 3 {
            game.handleInningChange()
        }
    }
    
    
}

struct InputButton: View, Identifiable, Codable {
    var text: String
    
    @Binding var isToggled: Bool
    @State var isHighlighted = false
    
    @ObservedObject var game: MLBGame
    
    var body: some View {
        Button(action: {
            isToggled.toggle()
            isHighlighted.toggle()
            game.pressedButtons.forEach { if $0.text != self.text { $0.isHighlighted = false; $0.isToggled = false } }
            game.pressedButtons.append(self)
        }, label: {
            ZStack {
                if isHighlighted {
                    Rectangle()
                        .foregroundStyle(Color.yellow)
                        .cornerRadius(5)
                }
                Rectangle()
                    .foregroundStyle(.white)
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
    
    enum CodingKeys: String, CodingKey {
        case text
        case isToggled
        case isHighlighted
        case id
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(isToggled, forKey: .isToggled)
        try container.encode(isHighlighted, forKey: .isHighlighted)
        try container.encode(id, forKey: .id)
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        text = try container.decode(String.self, forKey: .text)
        _isToggled = .constant(try container.decode(Bool.self, forKey: .isToggled))
        _isHighlighted = State(initialValue: try container.decode(Bool.self, forKey: .isHighlighted))
        id = try container.decode(UUID.self, forKey: .id)
        
        game = MLBGame()
    }
    
    init(text: String, isToggled: Binding<Bool>, game: MLBGame) {
        self.text = text
        self._isToggled = isToggled
        self.game = game
    }
}
