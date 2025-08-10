import SwiftUI

struct PlayerCardView: View {
    var player: MLBPlayer
    
    var body: some View {
        HStack {
            Image(player.team)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 60)
            VStack(alignment: .leading) {
                Text(player.name)
                    .font(.headline)
                    .fontWeight(.bold)
                Text(player.team)
                    .font(.subheadline)
                    .padding(.top, 2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(makePositionsString(player: player))
                .font(.caption)
                .padding(.horizontal)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(5)
        }
    }
}

#Preview {
    PlayerCardView(player: MLBPlayer())
}
