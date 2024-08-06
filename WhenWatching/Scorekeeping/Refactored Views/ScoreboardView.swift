//
//  ScoreboardView.swift
//  WhenWatching
//
//  Created by James . on 8/5/24.
//

import SwiftUI

struct ScoreboardView: View {
    var homeTeam: String
    var awayTeam: String
    var homeScore: Int
    var awayScore: Int
    var outs: Int
    var inning: Int
    var top: Bool // eventually probably pass MLBGame into this. if we cant transfer viewmodel into MLBGame this struct probably has to go.
    
    var body: some View {
        HStack {
            drawLogo(for: homeTeam)
            drawScore(runs: homeScore)
            VStack {
                OutsView(outs: outs)
                drawInning(top: top, inning)
            }
            drawScore(runs: awayScore)
            drawLogo(for: awayTeam)
        }
    }
    func drawLogo(for team: String) -> some View {
        Image(team)
            .resizable()
            .aspectRatio(contentMode: .fit)
    }
    func drawScore(runs: Int) -> some View {
        Text(String(runs))
            .font(.largeTitle)
            .fontWeight(.bold)
    }
    func drawInning(top: Bool, _ inning: Int) -> some View {
        HStack {
            Image(systemName: (top ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill"))
            Text(ordinalSuffix(of: inning))
                .font(.title2)
        }.foregroundStyle(Color.yellow)
    }
}
