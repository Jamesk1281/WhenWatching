//
//  GamesListView.swift
//  WhenWatching
//
//  Created by James . on 7/31/24.
//

import SwiftUI
import SwiftData

struct GamesListView: View {
    @Query var games: [MLBGame]
    @Environment(\.modelContext) var modelContext
    
    var body: some View {
        List {
            ForEach(games) { game in
                NavigationLink(destination: GameDetailView(game: game)) {
                    GameCardView(game: game)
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
