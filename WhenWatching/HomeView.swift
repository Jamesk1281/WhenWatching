import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) var modelContext
    @StateObject var game = MLBGame()
    
    var body: some View {
        NavigationStack {
            VStack {
                whenWatchingTitle
                Spacer()
                bases
                homePlate.padding(.bottom)
            }
        }
    }
    
    var whenWatchingTitle: some View {
        Text("⚾️ WhenWatching ⚾️")
            .font(.custom("Arial", size: 35))
            .fontWeight(.black)
            .padding(.init(top: 50, leading: 0, bottom: 0, trailing: 0))
    }
    
    var bases: some View {
        VStack {
            BaseNavigationDisplay(destination: GameFormView(game: game).onAppear { modelContext.insert(game) }, buttonText: "Start Scoring", color: .yellow)
            HStack(spacing: 50) {
                BaseNavigationDisplay(destination: PlayersView(), buttonText: "Players", color: .yellow)
                BaseNavigationDisplay(destination: GamesView(), buttonText: "Games", color: .yellow)
            }
        }
    }
    
    var homePlate: some View {
        HomePlateNavigationDisplay(destination: SettingsView(), buttonText: "Settings", color: .white)
            .frame(width: 200, height: 200)
    }
}

struct BaseNavigationDisplay<Destination: View>: View {
    let destination: Destination
    let buttonText: String
    let color: Color
    
    var body: some View {
        NavigationLink(destination: destination) {
            RoundedRectangle(cornerRadius: 10)
                .rotation(Angle(degrees: 45))
                .fill(color)
                .frame(width: 125, height: 125)
                .padding()
                .overlay(
                    VStack {
                        Text(buttonText)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                    }
                )
        }
    }
}

struct HomePlateNavigationDisplay<Destination: View>: View {
    let destination: Destination
    let buttonText: String
    let color: Color
    
    var body: some View {
        NavigationLink(destination: destination) {
            HomePlateShape()
                .fill(color)
                .overlay(
                    VStack {
                        Text(buttonText)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                    }
                )
        }
    }
}

struct HomePlateShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        // Starting point: top-middle
        path.move(to: CGPoint(x: width * 0.5, y: 0))
        
        // Top-right corner
        path.addLine(to: CGPoint(x: width * 0.85, y: height * 0.35))
        
        // Bottom-right corner
        path.addLine(to: CGPoint(x: width * 0.85, y: height * 0.75))
        
        // Bottom point (centered at the bottom)
        path.addLine(to: CGPoint(x: width * 0.5, y: height * 0.75))
        
        // Bottom-left corner
        path.addLine(to: CGPoint(x: width * 0.15, y: height * 0.75))
        
        // Top-left corner
        path.addLine(to: CGPoint(x: width * 0.15, y: height * 0.35))
        
        // Close the path by going back to the top-middle
        path.closeSubpath()
        
        return path
    }
}

#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: MLBGame.self, configurations: config)
        return HomeView(game: MLBGame())
            .modelContainer(container)
    } catch {
        fatalError("Failed to create model container.")
    }
}
