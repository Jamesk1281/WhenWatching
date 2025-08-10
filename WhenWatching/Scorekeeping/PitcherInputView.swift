import SwiftUI

struct PitcherInputView: View {
    @ObservedObject var game: MLBGame
    
    var body: some View {
        if game.inputtingPitcher {
            ZStack {
                pitcherInputOverlayShadow
                overlayBackground
                VStack(alignment: .center, spacing: 15) {
                    makePitcherInputField(top: game.top)
                    submitButton
                }
            }
        }
    }
    var pitcherInputOverlayShadow: some View {
        overlayShadow
            .onTapGesture {
                withAnimation {
                    game.inputtingPitcher = false
                }
            }
    }
    var submitButton: some View {
        Button("Submit") {
            if game.top {
                let newPitcher = MLBPlayer(name: game.currentPitcher.name, team: game.homeTeam.name, position: "SP", inningsPitched: [])
                game.homePitcher = newPitcher
            } else {
                let newPitcher = MLBPlayer(name: game.currentPitcher.name, team: game.awayTeam.name, position: "SP", inningsPitched: [])
                game.awayPitcher = newPitcher
            }
            
            withAnimation {
                game.inputtingPitcher = false
            }
            game.saveGameData()
        }
        .disabled(game.currentPitcher.name == "")
    }
    
    func makePitcherInputField(top: Bool) -> some View {
        if top {
            return TextField("Current \(game.homeTeam) Pitcher", text: $game.homePitcher.name)
                .autocorrectionDisabled()
        } else {
            return TextField("Current \(game.awayTeam) Pitcher", text: $game.awayPitcher.name)
                .autocorrectionDisabled()
        }
    }
}
