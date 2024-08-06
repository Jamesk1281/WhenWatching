//
//  LineupView.swift
//  WhenWatching
//
//  Created by James . on 7/29/24.
//

import SwiftUI

struct LineupView: View {
    var battingOrder: [MLBPlayer]
    var pitcher: MLBPlayer
    var team: String
    
    var body: some View {
        VStack {
            lineupHeader
            battingOrderEnumerated
            if pitcher.name != "" { pitcherLabel }
        }
        Spacer()
    }
    
    var lineupHeader: some View {
        Text("\(team) Batting Order")
            .fontWeight(.bold)
            .padding()
    }
    var battingOrderEnumerated: some View {
        ForEach(Array(battingOrder.enumerated()), id: \.element) { index, batter in
            Label("\(batter.name) • \(batter.position) • \(makeBatterLine(atBats: batter.atBatsThisGame))", systemImage: "\(index + 1).circle")
                .padding()
        }
    }
    var pitcherLabel: some View {
        Label("\(pitcher.name) • \(pitcher.position)", systemImage: "p.circle")
    }
}
