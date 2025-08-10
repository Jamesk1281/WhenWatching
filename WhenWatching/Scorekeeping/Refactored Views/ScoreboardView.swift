import SwiftUI

struct ScoreboardView: View {
    var game: MLBGame
    
    var body: some View {
        HStack {
            drawLogo(for: game.homeTeam.name)
            drawScore(runs: game.homeTeam.runs)
            VStack {
                OutsView(outs: game.outs)
                drawInning(top: game.top, game.inning)
            }
            drawScore(runs: game.awayTeam.runs)
            drawLogo(for: game.awayTeam.name)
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
