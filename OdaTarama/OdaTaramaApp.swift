import SwiftUI

@main
struct OdaTaramaApp: App {
    @StateObject private var store = ScanStore()
    @StateObject private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(router)
                .preferredColorScheme(.dark)
        }
    }
}
