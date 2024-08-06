//
//  WhenWatchingApp.swift
//  WhenWatching
//
//  Created by James . on 7/7/24.
//

import SwiftUI
import SwiftData

@main
struct WhileWatchingApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }.modelContainer(for: [MLBPlayer.self, MLBGame.self])
    }
}
