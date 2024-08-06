//
//  GameCardView.swift
//  WhenWatching
//
//  Created by James . on 7/31/24.
//

import SwiftUI

struct GameCardView: View {
    var game: MLBGame
    
    var body: some View {
        HStack {
            Image(game.winningTeam.name)
                .resizable()
                .aspectRatio(contentMode: .fit)
            Text("\(game.winningTeam.runs)")
                .fontWeight(.bold)
                .font(.title)
            VStack {
                Text(ordinalSuffix(of: game.innings))
                Text("Inning")
            }.foregroundStyle(.yellow).font(.footnote)
            Text("\(game.losingTeam.runs)")
                .fontWeight(.bold)
                .font(.largeTitle)
            Image(game.losingTeam.name)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}

#Preview {
    GameCardView(game: MLBGame())
}
