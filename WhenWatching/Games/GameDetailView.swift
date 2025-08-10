import SwiftUI
import SwiftData

struct GameDetailView: View {
    @ObservedObject var game: MLBGame
    @State var players: [MLBPlayer] // this needs to somehow become observedobject i think. until then this view doesnt update correctly
    
    var body: some View {
        ScoreboardView(game: game)
        HStack {
            makeBatterLabels(forHomeTeam: true)
            makeBatterLabels(forHomeTeam: false)
        }
        Spacer()
        NavigationLink( destination: ScorekeeperView(game: game)) {
            Text("Continue Scoring")
        }
    }
    
    func makeBatterLabels(forHomeTeam: Bool) -> some View {
        let playerData = forHomeTeam ? game.homePlayerData : game.awayPlayerData
        return VStack {
            ForEach(Array(playerData.enumerated()), id: \.element) { index, batter in
                if let queryIndex = players.firstIndex(where: { $0.id ==  batter.id }) {
                    PlayerLabelView(orderNumber: index, player: players[queryIndex]).padding(.vertical)
                } else { PlayerLabelView(orderNumber: index, player: batter).padding(.vertical) }
            }
            Spacer()
        }
    }
}
