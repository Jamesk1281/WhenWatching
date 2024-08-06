//
//  GameDetailView.swift
//  WhenWatching
//
//  Created by James . on 7/31/24.
//

import SwiftUI

struct GameDetailView: View {
    var game: MLBGame
    
    var body: some View {
        ScoreboardView(homeTeam: game.homeTeam.name, awayTeam: game.awayTeam.name, homeScore: game.homeTeam.runs, awayScore: game.awayTeam.runs, outs: 0, inning: game.innings, top: false)
        HStack {
            VStack {
                ForEach(Array(game.homePlayers.enumerated()), id: \.element) { index, batter in
                    Label("\(batter.name) • \(batter.position) • \(makeBatterLine(atBats: batter.atBatsThisGame))", systemImage: "\(index + 1).circle")
                        .padding() // press to take to playerdetailview
                }
            }
            VStack {
                ForEach(Array(game.awayPlayers.enumerated()), id: \.element) { index, batter in
                    Label("\(batter.name) • \(batter.position) • \(makeBatterLine(atBats: batter.atBatsThisGame))", systemImage: "\(index + 1).circle")
                        .padding()
                }
            }
        }
    }
}

#Preview {
    GameDetailView(game: MLBGame())
}
