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
        let splitTeamName = splitString(team) // FIXME: Convert team string to a custom type so city and team name are seperate
        return HStack {
            Image(team)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 100)
            VStack {
                makeNameText(name: splitTeamName[0], fontSize: 30)
                makeNameText(name: splitTeamName[1], fontSize: 40)
            }
            Spacer()
        }
        
        func makeNameText(name: String, fontSize: Int) -> some View {
            Text(name)
                .font(.custom("Copperplate", size: CGFloat(fontSize), relativeTo: .title))
                .minimumScaleFactor(0.1)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    var battingOrderEnumerated: some View {
        ForEach(Array(battingOrder.enumerated()), id: \.element) { index, batter in
            PlayerLabelView(orderNumber: index, player: batter).padding(.vertical)
        }
    }
    var pitcherLabel: some View {
        Label("\(pitcher.name) • \(pitcher.defensivePositionThisGame)", systemImage: "p.circle")
    }
}
