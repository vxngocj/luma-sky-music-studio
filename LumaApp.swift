import SwiftUI

@main
struct LumaApp: App {
    @StateObject private var library = SongLibrary()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
        }
    }
}
