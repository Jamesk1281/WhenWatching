//
//  GamesView.swift
//  WhenWatching
//
//  Created by James . on 7/31/24.
//

import SwiftUI
import SwiftData

struct GamesView: View {
    @Query var games: [MLBGame]
    
    @State var sortOrder = SortDescriptor(\MLBPlayer.name)
    @State var searchText = ""
    
    var body: some View {
        NavigationStack {
            GamesListView( searchString: searchText)
                .navigationTitle("Players")
                .searchable(text: $searchText)
        }
    }
}
#Preview {
    GamesView()
}
