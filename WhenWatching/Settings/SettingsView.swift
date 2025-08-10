import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) var modelContext
    
    var body: some View {
        Button("Reset all player and game data") {
            do {
                try modelContext.delete(model: MLBPlayer.self)
                try modelContext.delete(model: AtBat.self)
                try modelContext.delete(model: InningPitched.self)
                try modelContext.delete(model: BatterFaced.self)
                try modelContext.delete(model: MLBGame.self)
            } catch {
                print("Failed to clear all data")
            }
        }
    }
}
