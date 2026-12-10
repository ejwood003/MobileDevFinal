import SwiftData
import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [WorkOrder.self, LogEntry.self])
    }
}

struct RootView: View {
    var body: some View {
        VStack(spacing: 0) {
            CaptionBanner()
            BoardView()
        }
        .tint(Color(red: 0.0, green: 0.18, blue: 0.36))
    }
}
