import SwiftUI
import SwiftData

struct PlayerLabelView<P: BaseballPlayer>: View {
    
    var orderNumber: Int
    var player: P
    
    var typedPlayer: MLBPlayer {
        if player is MLBPlayer {
            return player as! MLBPlayer
        } else {
            return MLBPlayer(playerThisGame: player as! MLBPlayerThisGame)
        }
    }
    
    var body: some View {
        HStack {
            Image(systemName: "\(orderNumber + 1).circle")
            NavigationLink(destination: PlayerDetailView(player: typedPlayer)) {
                Text(player.name).fontWeight(.bold)
            }
            Text("• \(player.defensivePositionThisGame) • \(makeBatterLine(atBats: player.atBatsThisGame))")
        }
    }
}

#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: MLBPlayer.self, configurations: config)
        return PlayerLabelView(orderNumber: 1, player: MLBPlayer(name: "Rafael Devers", team: "Boston Red Sox", position: "3B", atBats: []))
            .modelContainer(container)
    } catch {
        fatalError("Failed to create model container.")
    }
}
