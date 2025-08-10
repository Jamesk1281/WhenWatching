import SwiftUI
import SwiftData

struct GameFormView: View {
    
    @ObservedObject var game: MLBGame
    @Environment(\.modelContext) var modelContext
    
    var body: some View {
        Form {
            teamFields
            hasGameStartedToggle
            if game.gameStarted {
                Section { inningFields }
                outsField
                scoreFields
            }
        }
        teamLogos.padding(.bottom)
        startScoringButton
    }
    
    var scoreFields: some View {
        Section {
            Stepper("Home Score: \(game.homeTeam.runs)", value: $game.homeTeam.runs)
                .onChange(of: game.homeTeam.runs) {
                    if game.homeTeam.runs < 0 { game.homeTeam.runs = 0 }
                }
            Stepper("Away Score: \(game.awayTeam.runs)", value: $game.awayTeam.runs)
                .onChange(of: game.awayTeam.runs) {
                    if game.awayTeam.runs < 0 { game.awayTeam.runs = 0 }
                }
        }
    }
    var outsField: some View {
        Stepper("\(game.outs) Outs", value: $game.outs)
            .onChange(of: game.outs) {
                if game.outs < 0 { game.outs = 0 } else if game.outs > 2 { game.outs = 2 }
            }
    }
    var inningFields: some View {
        Section {
            Stepper("\(game.top ? "Top of the " : "Bottom of the ")\(ordinalSuffix(of: game.inning)) Inning", value: $game.inning)
                .onChange(of: game.inning) {
                    if game.inning < 1 { game.inning = 1 }
                }
            Picker("", selection: $game.top) {
                Image(systemName: "arrowtriangle.up.fill").tag(true)
                Image(systemName: "arrowtriangle.down.fill").tag(false)
            }.pickerStyle(.segmented)
        }
    }
    var teamFields: some View {
        Section {
            Picker("Home Team", selection: $game.homeTeam.name.animation()) {
                ForEach(MLBTeams, id: \.self) { team in
                    Text(team).tag(team)
                }
            }
            Picker("Away Team", selection: $game.awayTeam.name.animation()) {
                ForEach(MLBTeams, id: \.self) { team in
                    Text(team).tag(team)
                }
            }
        }
    }
    var hasGameStartedToggle: some View {
        Toggle("Game Has Started", isOn: $game.gameStarted)
    }
    
    @ViewBuilder
    var teamLogos: some View {
        if game.homeTeam.name != "" || game.awayTeam.name != "" {
            HStack {
                Image(game.awayTeam.name)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                Text("@")
                    .fontWeight(.black)
                Image(game.homeTeam.name)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
        }
    }
    
    var startScoringButton: some View {
        NavigationLink("Start Scoring", destination: ScorekeeperView(game: game))
            .disabled(game.homeTeam.name == "" || game.awayTeam.name == "" || game.homeTeam.name == game.awayTeam.name)
    }
}

#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: MLBGame.self, configurations: config)
        return GameFormView(game: MLBGame())
            .modelContainer(container)
    } catch {
        fatalError("Failed to create model container.")
    }
}
