import SwiftUI
import GoogleMobileAds

@main
struct AssetRankingApp: App {
    @State private var showSplash = true
    
    init() {
        // AdMob SDK 초기화
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        print("✅ AdMob SDK 초기화 완료")
    }
    
    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation(.easeOut(duration: 0.5)) {
                                showSplash = false
                            }
                        }
                    }
            } else {
                ContentView()
            }
        }
    }
}
