import SwiftUI
import SwiftData

struct PlayerDetailView: View {
    @ObservedObject var player: MLBPlayer
    
    let displayableStats: [Float]
    
    init(player: MLBPlayer) {
        self.player = player
        
        displayableStats = [player.battingAverage, player.RBIs, player.HRs]
    }
    
    var body: some View {
        logoAndName
        basicBatterInfo
            List {
                Section(header: Text("Basic Stats")) {
                    makeStatLine(for: player.battingAverage, title: "Batting Average")
                    makeStatLine(for: player.RBIs, title: "RBIs", isWholeNumber: true)
                    makeStatLine(for: player.HRs, title: "Home Runs", isWholeNumber: true)
                }
                Section(header: Text("Advanced Stats")) {
                    makeStatLine(for: player.obp, title: "On-Base Percentage (OBP)")
                    makeStatLine(for: player.slg, title: "Slugging Percentage (SLG)")
                    makeStatLine(for: player.ops, title: "On-Base Plus Slugging (OPS)")
                }
                Section(header: Text("Extra Base Hits")) {
                    makeStatLine(for: player.doubles, title: "Doubles", isWholeNumber: true)
                    makeStatLine(for: player.triples, title: "Triples", isWholeNumber: true)
                }
            }
        
        Spacer()
    }
    
    var logoAndName: some View {
        HStack {
            teamLogo
            nameStack
        }.padding(.horizontal)
    }
    var basicBatterInfo: some View {
        HStack {
            VStack {
                Text("Position")
                Text(makePositionsString(player: player))
            }.font(.custom("Copperplate", size: CGFloat(20), relativeTo: .body))
            Spacer()
            VStack {
                Text("At-Bats")
                Text(String(player.atBats.count))
            }.font(.custom("Copperplate", size: CGFloat(20), relativeTo: .body))
        }.padding(.horizontal, 50)
    }
    
    var teamLogo: some View {
        Image(player.team).resizable().aspectRatio(contentMode: .fit)
    }
    var nameStack: some View {
        let firstAndLastName = splitString(player.name)
        
        return VStack {
            makeNameText(name: firstAndLastName[0], fontSize: 30)
            makeNameText(name: firstAndLastName[1], fontSize: 50)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 10)
        
        func makeNameText(name: String, fontSize: Int) -> some View {
            Text(name)
                .font(.custom("Copperplate", size: CGFloat(fontSize), relativeTo: .title))
                .minimumScaleFactor(0.1)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    func makeStatLine(for stat: Float, title: String, isWholeNumber: Bool = false) -> some View {
        HStack {
            Text(title)
            Spacer()
            if isWholeNumber {
                Text(String(Int(stat)))
            } else {
                Text(String(stat))
            }
        }.padding(.horizontal, 20)
    }
}


#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: MLBPlayer.self, configurations: config)
        let example = MLBPlayer(name: "Jose Altuve", team: "Houston Astros", position: "SS")
        return PlayerDetailView(player: example)
            .modelContainer(container)
    } catch {
        fatalError("Failed to create model container.")
    }
}
