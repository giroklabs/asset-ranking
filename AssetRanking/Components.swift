import SwiftUI
import GoogleMobileAds

// MARK: - AdMob Banner View
struct AdMobBannerView: UIViewRepresentable {
    let adUnitID: String
    
    init(adUnitID: String = "ca-app-pub-4376736198197573/6499265322") {
        self.adUnitID = adUnitID
    }
    
    func makeUIView(context: Context) -> GADBannerView {
        let bannerView = GADBannerView(adSize: GADAdSizeBanner)
        bannerView.adUnitID = adUnitID
        
        // iOS 15+ 에서는 windowScene을 사용
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            bannerView.rootViewController = window.rootViewController
        }
        
        bannerView.delegate = context.coordinator
        bannerView.load(GADRequest())
        return bannerView
    }
    
    func updateUIView(_ uiView: GADBannerView, context: Context) {
        // Updates handled automatically
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, GADBannerViewDelegate {
        var parent: AdMobBannerView
        
        init(_ parent: AdMobBannerView) {
            self.parent = parent
        }
        
        func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
            print("✅ AdMob 배너 광고가 성공적으로 로드되었습니다.")
        }
        
        func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
            print("❌ AdMob 배너 광고 로드 실패: \(error.localizedDescription)")
        }
    }
}

// MARK: - Card View
struct CardView<Content: View>: View {
    let content: Content
    let cornerRadius: CGFloat
    let shadowRadius: CGFloat
    let backgroundColor: Color
    
    init(
        cornerRadius: CGFloat = AppTheme.cardCornerRadius,
        shadowRadius: CGFloat = 8,
        backgroundColor: Color = Color(.secondarySystemBackground),
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.backgroundColor = backgroundColor
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(AppTheme.smallPadding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)
                    .shadow(
                        color: AppTheme.cardShadow,
                        radius: shadowRadius,
                        x: 0,
                        y: 2
                    )
            )
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(AnimationHelper.quick, value: configuration.isPressed)
    }
}

// MARK: - App Title View
struct AppTitleView: View {
    var baseSize: CGFloat = 20
    var body: some View {
        HStack(spacing: 2) {
            GradientText(
                text: "자산랭킹",
                font: AppTheme.getFont(size: baseSize, weight: .bold),
                gradient: AppTheme.pinkGradient
            )
            Text("AssetRank")
                .font(AppTheme.getFont(size: baseSize * 0.5, weight: .light))
                .foregroundColor(.secondary)
                .baselineOffset(-2)
        }
    }
}

// MARK: - Gradient Text
struct GradientText: View {
    let text: String
    let font: Font
    let gradient: LinearGradient
    
    var body: some View {
        Text(text)
            .font(font)
            .foregroundColor(.clear)
            .overlay(
                gradient
            )
            .mask(
                Text(text).font(font)
            )
    }
}

// MARK: - Signature View
struct SignatureView: View {
    var body: some View {
        EmptyView()
    }
}

// MARK: - Top Separator
struct TopSeparator: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        Rectangle()
            .fill(Color(UIColor.separator).opacity(colorScheme == .dark ? 0.25 : 0.18))
            .frame(height: 0.75)
            .cornerRadius(0.5)
            .padding(.horizontal, 12)
    }
}

// MARK: - Loading View
struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.primary))
            
            Text("로딩 중...")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .opacity(isAnimating ? 1.0 : 0.8)
        .animation(
            Animation.easeInOut(duration: 1.0)
                .repeatForever(autoreverses: true),
            value: isAnimating
        )
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Rank Badge
struct RankBadge: View {
    let percentile: Double
    let showDescription: Bool
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(rankText)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(RankColorHelper.colorForRank(percentile))
            
            if showDescription {
                Text(rankDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var rankText: String {
        if percentile >= 50 {
            return "상위 \(String(format: "%.0f", percentile))%"
        } else {
            return "하위 \(String(format: "%.0f", 100 - percentile))%"
        }
    }
    
    private var rankDescription: String {
        if percentile >= 50 {
            return "상위 \(String(format: "%.2f", percentile))%"
        } else {
            return "하위 \(String(format: "%.2f", 100 - percentile))%"
        }
    }
}

// MARK: - Result Card
struct ResultCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let color: Color
    
    var body: some View {
        CardView(cornerRadius: 16, shadowRadius: 8) {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(AppTheme.getFont(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(value)
                    .font(AppTheme.getFont(size: 24, weight: .bold))
                    .foregroundColor(color)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(AppTheme.getFont(size: 14, weight: .light))
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

// MARK: - Back Button
struct BackButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                Text("다시 입력")
                    .font(AppTheme.getFont(size: 16, weight: .semibold))
            }
            .foregroundColor(.blue)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - AdMob Banner Wrapper
// AdMobBannerView.swift에 정의된 실제 AdMob 배너를 사용합니다
// (별도 파일에 정의되어 있으므로 여기서는 선언만 합니다)

// MARK: - 자산 순위 시각화 컴포넌트 (아파트)
struct AssetRankingVisualization: View {
    let percentile: Double
    let netWorth: Int
    
    private let apartmentHeight: CGFloat = 200
    private let floorHeight: CGFloat = 25
    private let totalFloors = 8
    
    var body: some View {
        VStack(spacing: 16) {
            titleSection
            apartmentVisualization
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
    
    private var titleSection: some View {
        VStack(spacing: 4) {
            Text("나는 \(floorName)에 살고 있어요")
                .font(AppTheme.getFont(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            
            Text("내 순자산 \(netWorth.formattedKorean)")
                .font(AppTheme.getFont(size: 14, weight: .light))
                .foregroundColor(.secondary)
        }
    }
    
    private var apartmentVisualization: some View {
        HStack(alignment: .top, spacing: 20) {
            apartmentBuilding
            rankingScale
        }
    }
    
    private var apartmentBuilding: some View {
        VStack(spacing: 0) {
            penthouseFloor
            floorsSection
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private var penthouseFloor: some View {
        Rectangle()
            .fill(LinearGradient(
                gradient: Gradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: 100, height: 15)
            .overlay(
                Text("팬트하우스")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white)
            )
            .overlay(
                userPositionIndicatorForPenthouse
            )
    }
    
    private var userPositionIndicatorForPenthouse: some View {
        Group {
            if userFloorNumber == -1 {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Text("나")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .offset(x: 35)
            }
        }
    }
    
    private var floorsSection: some View {
        ForEach((0..<totalFloors), id: \.self) { floor in
            floorView(for: floor)
        }
    }
    
    private func floorView(for floor: Int) -> some View {
        Rectangle()
            .fill(floorColor(for: floor))
            .frame(width: 100, height: floorHeight)
            .overlay(floorContent(for: floor))
            .overlay(userPositionIndicator(for: floor))
    }
    
    private func floorContent(for floor: Int) -> some View {
        VStack(spacing: 2) {
            Text("\(totalFloors - floor)층")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white)
            
            Text(floorAssetAmount(for: floor))
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
        }
    }
    
    private func userPositionIndicator(for floor: Int) -> some View {
        Group {
            if isUserFloor(floor) {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Text("나")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .offset(x: 35)
            }
        }
    }
    
    private var groundFloor: some View {
        Rectangle()
            .fill(Color.brown.opacity(0.8))
            .frame(width: 100, height: 20)
            .overlay(
                Text("상가")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
            )
            .overlay(
                Group {
                    if userFloorNumber == 7 {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Text("나")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 35)
                    }
                }
            )
    }
    
    private var rankingScale: some View {
        VStack(alignment: .leading, spacing: 7) {
            penthouseRanking
            floor8Ranking
            floor7Ranking
            floor6Ranking
            floor5Ranking
            floor4Ranking
            floor3Ranking
            floor2Ranking
            floor1Ranking
        }
        .padding(.leading, 8)
    }
    
    private var penthouseRanking: some View {
        HStack {
            Text("상위 0.1%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.red)
            Spacer()
            Text("팬트하우스 50억원+")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 5000000000 ? 1.0 : 0.3)
    }
    
    private var floor8Ranking: some View {
        HStack {
            Text("상위 1%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.orange)
            Spacer()
            Text("8층 20억원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 2000000000 && netWorth < 5000000000 ? 1.0 : 0.3)
    }
    
    private var floor7Ranking: some View {
        HStack {
            Text("상위 5%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.yellow)
            Spacer()
            Text("7층 12억원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 1200000000 && netWorth < 2000000000 ? 1.0 : 0.3)
    }
    
    private var floor6Ranking: some View {
        HStack {
            Text("상위 10%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.green)
            Spacer()
            Text("6층 9억원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 900000000 && netWorth < 1200000000 ? 1.0 : 0.3)
    }
    
    private var floor5Ranking: some View {
        HStack {
            Text("상위 25%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.cyan)
            Spacer()
            Text("5층 4.5억원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 450000000 && netWorth < 900000000 ? 1.0 : 0.3)
    }
    
    private var floor4Ranking: some View {
        HStack {
            Text("상위 50%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.blue)
            Spacer()
            Text("4층 2.4억원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 240000000 && netWorth < 450000000 ? 1.0 : 0.3)
    }
    
    private var floor3Ranking: some View {
        HStack {
            Text("상위 75%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.indigo)
            Spacer()
            Text("3층 1.2억원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 120000000 && netWorth < 240000000 ? 1.0 : 0.3)
    }
    
    private var floor2Ranking: some View {
        HStack {
            Text("상위 90%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.pink)
            Spacer()
            Text("2층 5천만원")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth >= 50000000 && netWorth < 120000000 ? 1.0 : 0.3)
    }
    
    private var floor1Ranking: some View {
        HStack {
            Text("하위 10%")
                .font(AppTheme.getFont(size: 12, weight: .semibold))
                .foregroundColor(.purple)
            Spacer()
            Text("1층 5천만원미만")
                .font(AppTheme.getFont(size: 12, weight: .medium))
                .foregroundColor(.primary)
        }
        .opacity(netWorth < 50000000 ? 1.0 : 0.3)
    }
    
    private var floorName: String {
        // 2025년 가계금융복지조사 실제 데이터 기반
        if netWorth >= 5000000000 {  // 50억 이상
            return "팬트하우스"
        } else if netWorth >= 2000000000 {  // 20억 이상 (상위 1%)
            return "8층"
        } else if netWorth >= 1200000000 {  // 12억 이상 (상위 5%)
            return "7층"
        } else if netWorth >= 900000000 {   // 9억 이상 (상위 10%)
            return "6층"
        } else if netWorth >= 450000000 {   // 4.5억 이상 (상위 25%)
            return "5층"
        } else if netWorth >= 240000000 {   // 2.4억 이상 (상위 50%, 중위값)
            return "4층"
        } else if netWorth >= 120000000 {   // 1.2억 이상 (상위 75%)
            return "3층"
        } else if netWorth >= 50000000 {    // 5천만원 이상 (상위 90%)
            return "2층"
        } else {
            return "1층"
        }
    }
    
    private func isUserFloor(_ floor: Int) -> Bool {
        let userFloor = userFloorNumber
        // 팬트하우스는 별도 처리되므로 일반 층에서는 false
        if userFloor == -1 {
            return false
        }
        return floor == userFloor
    }
    
    private var userFloorNumber: Int {
        // 2025년 가계금융복지조사 실제 데이터 기반
        if netWorth >= 5000000000 {  // 50억 이상
            return -1  // 팬트하우스
        } else if netWorth >= 2000000000 {  // 20억 이상 (상위 1%)
            return 0  // 8층 - floor 0 = 8층
        } else if netWorth >= 1200000000 {  // 12억 이상 (상위 5%)
            return 1  // 7층 - floor 1 = 7층
        } else if netWorth >= 900000000 {   // 9억 이상 (상위 10%)
            return 2  // 6층 - floor 2 = 6층
        } else if netWorth >= 450000000 {   // 4.5억 이상 (상위 25%)
            return 3  // 5층 - floor 3 = 5층
        } else if netWorth >= 240000000 {   // 2.4억 이상 (상위 50%)
            return 4  // 4층 - floor 4 = 4층
        } else if netWorth >= 120000000 {   // 1.2억 이상 (상위 75%)
            return 5  // 3층 - floor 5 = 3층
        } else if netWorth >= 50000000 {    // 5천만원 이상 (상위 90%)
            return 6  // 2층 - floor 6 = 2층
        } else {
            return 7  // 1층 - floor 7 = 1층
        }
    }
    
    private func floorColor(for floor: Int) -> Color {
        let colors: [Color] = [
            Color.red.opacity(0.9),        // 8층 (floor 0)
            Color.red.opacity(0.7),        // 7층 (floor 1)
            Color.orange.opacity(0.7),     // 6층 (floor 2)
            Color.yellow.opacity(0.7),     // 5층 (floor 3)
            Color.green.opacity(0.7),      // 4층 (floor 4)
            Color.blue.opacity(0.7),       // 3층 (floor 5)
            Color.purple.opacity(0.7),     // 2층 (floor 6)
            Color.brown.opacity(0.6)       // 1층 (floor 7)
        ]
        return colors[min(floor, colors.count - 1)]
    }
    
    private func floorAssetAmount(for floor: Int) -> String {
        let amounts = [
            "20억원",     // 8층 (floor 0) - 상위 1%
            "12억원",     // 7층 (floor 1) - 상위 5%
            "9억원",      // 6층 (floor 2) - 상위 10%
            "4.5억원",    // 5층 (floor 3) - 상위 25%
            "2.4억원",    // 4층 (floor 4) - 상위 50% (중위값)
            "1.2억원",    // 3층 (floor 5) - 상위 75%
            "5천만원",    // 2층 (floor 6) - 상위 90%
            "5천만원미만"  // 1층 (floor 7) - 하위 10%
        ]
        return amounts[min(floor, amounts.count - 1)]
    }
}

// MARK: - Wave Divider
struct WaveDivider: View {
    var body: some View {
        Wave()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 1.0, green: 0.2, blue: 0.5),
                        Color(red: 0.6, green: 0.3, blue: 0.9)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                lineWidth: 2
            )
            .frame(height: 8)
    }
}

struct Wave: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let midHeight = height / 2
        
        path.move(to: CGPoint(x: 0, y: midHeight))
        
        // 뾰족한 물결 모양 그리기 (7개의 삼각형)
        let waveWidth = width / 7
        
        for i in 0..<7 {
            let startX = CGFloat(i) * waveWidth
            let midX = startX + waveWidth / 2
            let endX = startX + waveWidth
            let peakY = i % 2 == 0 ? 0.0 : height
            
            // 뾰족한 삼각형 모양
            path.addLine(to: CGPoint(x: midX, y: peakY))
            path.addLine(to: CGPoint(x: endX, y: midHeight))
        }
        
        return path
    }
}

