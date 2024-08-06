//
//  PlayersListView.swift
//  WhenWatching
//
//  Created by James . on 7/22/24.
//

import SwiftUI
import SwiftData

struct PlayersListView: View {
    @Query var players: [MLBPlayer]
    @Environment(\.modelContext) var modelContext
    
    var body: some View {
        List {
            ForEach(players) { player in
                NavigationLink(destination: PlayerDetailView(player: player)) {
                    PlayerCardView(player: player)
                }
            }
            .onDelete(perform: deletePlayer)
        }
    }
    
    init(sort: SortDescriptor<MLBPlayer>, searchString: String) {
        _players = Query(filter: #Predicate {
            if searchString.isEmpty {
                return true
            } else {
                return $0.name.localizedStandardContains(searchString)
            }
        }, sort: [sort])
    }
    
    func deletePlayer(_ indexSet: IndexSet) {
        for index in indexSet {
            let player = players[index]
            modelContext.delete(player)
        }
    }
}

#Preview {
    PlayersListView(sort: SortDescriptor(\MLBPlayer.name), searchString: "")
}
