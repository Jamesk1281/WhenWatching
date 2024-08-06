//
//  PlayerDetailView.swift
//  WhenWatching
//
//  Created by James . on 7/7/24.
//

import SwiftUI
import SwiftData

struct PlayerDetailView: View {
    var player: MLBPlayer
    
    var body: some View {
        Text(player.name)
        Text(player.team)
        Text(player.position)
        Text(String(player.battingAverage))
    }
}

//#Preview {
//    do {
//        let config = ModelConfiguration(isStoredInMemoryOnly: true)
//        let container = try ModelContainer(for: MLBPlayer.self, configurations: config)
//        let example = MLBPlayer(name: "Carlos Correa", team: "Astros", position: "SS") 
//        return PlayerDetailView(player: example)
//            .modelContainer(container)
//    } catch {
//        fatalError("Failed to create model container.")
//    }
//}
