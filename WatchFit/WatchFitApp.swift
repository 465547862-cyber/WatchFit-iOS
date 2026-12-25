import SwiftUI

@main
struct WatchFitApp: App {
    @StateObject private var healthManager = HealthKitManager()
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthManager)
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .task {
                    await healthManager.requestAndSync(into: store)
                }
                .onOpenURL { url in
                    store.handleIncomingURL(url)
                }
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView(switchToTab: { selectedTab = $0 })
                .tabItem {
                    Label("概览", systemImage: "figure.run.circle.fill")
                }
                .tag(0)

            TrainingView()
                .tabItem {
                    Label("训练", systemImage: "dumbbell.fill")
                }
                .tag(1)

            NutritionView()
                .tabItem {
                    Label("饮食", systemImage: "fork.knife")
                }
                .tag(2)

            HealthDashboardView()
                .tabItem {
                    Label("看板", systemImage: "chart.xyaxis.line")
                }
                .tag(3)

            ToolsView()
                .tabItem {
                    Label("我的", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(Color(red: 0.57, green: 0.91, blue: 0.16))
    }
}
