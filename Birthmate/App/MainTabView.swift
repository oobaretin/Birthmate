import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var birthdateStore: BirthdateStore
    @State private var selectedTab: AppTab = .today
    @State private var showWelcomeTips = WelcomeTipsStore.shouldShow

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView(selectedTab: $selectedTab)
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
                .tag(AppTab.today)

            HomeView()
                .tabItem { Label("Birthmates", systemImage: "person.2.fill") }
                .tag(AppTab.people)

            OnThisDayView()
                .tabItem { Label("On This Day", systemImage: "clock.fill") }
                .tag(AppTab.history)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(BirthmateTheme.accent)
        .sheet(isPresented: $showWelcomeTips) {
            WelcomeTipsView {
                WelcomeTipsStore.markSeen()
                showWelcomeTips = false
            }
            .environmentObject(birthdateStore)
        }
        .onAppear {
            AppLaunchStore.recordLaunchIfNeeded()
            #if DEBUG
            if let tab = ScreenshotLaunchConfig.selectedTab {
                selectedTab = tab
            }
            #endif
        }
    }
}
