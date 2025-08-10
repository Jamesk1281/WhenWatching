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
                .font(.title2)
            VStack {
                Label(ordinalSuffix(of: game.inning), systemImage: game.top ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                    .font(.footnote)
                Text(makeSimpleDateRepresentation(of: game.dateInitialized))
                    .font(.caption2)
                    .padding(.vertical, 5)
            }.foregroundStyle(.yellow).layoutPriority(1)
            Text("\(game.losingTeam.runs)")
                .fontWeight(.bold)
                .font(.title2)
            Image(game.losingTeam.name)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}
