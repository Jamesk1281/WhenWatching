//
//  HomeView.swift
//  WhenWatching
//
//  Created by James . on 7/10/24.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @StateObject var scorekeepingViewModel = ScorekeepingViewModel()
    @Environment(\.modelContext) var modelContext
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                NavigationLink(destination: PlayersView()) {
                    Text("PlayersView")
                }
                NavigationLink(destination: GamesView()) {
                    Text("GamesView")
                }
                NavigationLink(destination: GameFormView(viewModel: scorekeepingViewModel)) {
                    Text("ScorekeeperView")
                }
                Button("Reset model container data") {
                    do {
                        try modelContext.delete(model: MLBPlayer.self)
                        try modelContext.delete(model: AtBat.self)
                        try modelContext.delete(model: InningPitched.self)
                        try modelContext.delete(model: BatterFaced.self)
                        try modelContext.delete(model: MLBGame.self)
                    } catch {
                        print("Failed to clear all data")
                    }
                }
            }
        }
    }
}


#Preview {
    HomeView()
}
