import SwiftUI
import GoogleMobileAds

@main
struct AssetRankingApp: App {
    @State private var showSplash = !ProcessInfo.processInfo.arguments.contains("-noSplash")

    init() {
        if !AdMobBannerView.isHidden { GADMobileAds.sharedInstance().start(completionHandler: nil) }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                if showSplash {
                    SplashView().transition(.opacity)
                }
            }
            .tint(AppTheme.accent)
            .task {
                try? await Task.sleep(for: .seconds(1.6))
                withAnimation(.easeOut(duration: 0.4)) { showSplash = false }
            }
        }
    }
}
