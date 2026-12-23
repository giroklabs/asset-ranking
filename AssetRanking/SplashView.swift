import SwiftUI

/// 앱 아이콘과 같은 그림: 높이가 다른 세 동, 가장 높은 동 꼭대기 창에 불
struct SplashView: View {
    var body: some View {
        ZStack {
            AppTheme.night.ignoresSafeArea()
            VStack(spacing: 24) {
                HStack(alignment: .bottom, spacing: 8) {
                    tower(height: 64)
                    tower(height: 108)
                    tower(height: 160)
                        .foregroundStyle(AppTheme.nightText)
                        .overlay(alignment: .top) {
                            VStack(spacing: 16) {
                                window(AppTheme.windowLit)
                                window(AppTheme.night)
                                window(AppTheme.night)
                            }
                            .padding(.top, 16)
                        }
                }
                .foregroundStyle(AppTheme.windowBelow)
                Text("자산랭킹")
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.nightText)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("자산랭킹")
    }

    private func tower(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 6).frame(width: 52, height: height)
    }

    private func window(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 26, height: 32)
    }
}
