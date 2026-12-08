import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            switch router.screen {
            case .home:
                HomeView()
            case .scan:
                ScanSessionView()
            case .result:
                ResultView()
            case .walk:
                WalkView()
            case .saved:
                SavedListView()
            }
        }
        .animation(.easeInOut(duration: 0.28), value: router.screen)
    }
}
