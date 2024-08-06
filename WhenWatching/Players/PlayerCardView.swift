//
//  PlayerCardView.swift
//  WhenWatching
//
//  Created by James . on 7/31/24.
//

import SwiftUI

struct PlayerCardView: View {
    var player: MLBPlayer
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(player.name)
                Text(player.team)
            }
            Spacer()
            Text(player.position)
        }
    }
}

#Preview {
    PlayerCardView(player: MLBPlayer())
}
