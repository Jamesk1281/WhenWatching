import SwiftUI
import SwiftData

struct GamesView: View {
    @Query var games: [MLBGame]
    
    @State var sortOrder = SortDescriptor(\MLBPlayer.name)
    @State var searchText = ""
    
    var body: some View {
        NavigationStack {
            GamesListView(searchString: searchText)
                .navigationTitle("Games")
                .searchable(text: $searchText)
        }
    }
}

#Preview {
    GamesView()
}
