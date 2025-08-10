import SwiftUI
import SwiftData

struct GamesListView: View {
    @Query var games: [MLBGame]
    @Query var players: [MLBPlayer]
    @Environment(\.modelContext) var modelContext
    
    var body: some View {
        List {
            ForEach(games) { game in
                if game.homeTeam.name != "" && game.awayTeam.name != "" {
                    NavigationLink(destination: GameDetailView(game: game, players: players)) {
                        GameCardView(game: game)
                    }
                }
            }
            .onDelete(perform: deleteGame)
        }
    }
    
    init(searchString: String) {
        _games = Query(filter: #Predicate {
            if searchString.isEmpty {
                return true
            } else {
                return $0.homeTeam.name.localizedStandardContains(searchString) && $0.awayTeam.name.localizedStandardContains(searchString)
            }
        })
    }
    
    func deleteGame(_ indexSet: IndexSet) {
        for index in indexSet {
            let game = games[index]
            modelContext.delete(game)
        }
    }
}

#Preview {
    GamesListView(searchString: "")
}
