import SwiftUI
import GoogleMobileAds

struct AdMobBannerView: UIViewRepresentable {
    static var isHidden: Bool { ProcessInfo.processInfo.arguments.contains("-noAds") }

    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = "ca-app-pub-4376736198197573/6499265322"
        banner.rootViewController = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }.first?.windows.first?.rootViewController
        banner.load(GADRequest())
        return banner
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {}
}
