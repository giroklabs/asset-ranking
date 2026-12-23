import SwiftUI

/// 앱 아이콘과 같은 그림: 화면 아래에서 올라온 아파트 한 동, 창 하나에만 불
struct SplashView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            AppTheme.night
            VStack(spacing: 0) {
                Text("자산랭킹")
                    .font(.title.bold())
                    .foregroundStyle(AppTheme.nightText)
                    .padding(.bottom, 48)
                UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8)
                    .frame(width: 56, height: 24)
                VStack(spacing: 20) {
                    ForEach(0..<6, id: \.self) { row in
                        HStack(spacing: 12) {
                            ForEach(0..<2, id: \.self) { column in
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(row == 1 && column == 1 ? AppTheme.windowLit : AppTheme.night)
                                    .frame(width: 60, height: 44)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 64)
                .background(UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14))
            }
            .foregroundStyle(AppTheme.nightText)
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("자산랭킹")
        .statusBarHidden()
    }
}
