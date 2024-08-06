//
//  PlayersView.swift
//  WhenWatching
//
//  Created by James . on 7/7/24.
//

import SwiftUI
import SwiftData

struct PlayersView: View {
    @Query var players: [MLBPlayer]
    @Environment(\.modelContext) var modelContext
    
    @State var sortOrder = SortDescriptor(\MLBPlayer.name)
    @State var searchText = ""
    
    var body: some View {
        NavigationStack {
            PlayersListView(sort: sortOrder, searchString: searchText)
                .navigationTitle("Players")
                .searchable(text: $searchText)
                .toolbar {
                    Menu("Sort", systemImage: "arrow.up.arrow.down") {
                        Picker("Sort", selection: $sortOrder) {
                            Text("Name")
                                .tag(SortDescriptor(\MLBPlayer.name))
                            Text("Team")
                                .tag(SortDescriptor(\MLBPlayer.team))
//                            Text("AVG")
//                                .tag(SortDescriptor(\MLBPlayer.battingAverage))
//                            Text("OPS")
//                                .tag(SortDescriptor(\MLBPlayer.ops))
                            // while i would love to be able to sort by specific stats here, @query does not yet support access to computed properties, and these sortdescriptors above can only accept properties. other options would be to completely rewire how the sort works by doing something along the lines of moving it down a level and making a copy of the players array and sorting from there. or somehow find another way to calculate the stats.
                        }
                    }
                }
        }
    }
}

#Preview {
    PlayersView()
}
