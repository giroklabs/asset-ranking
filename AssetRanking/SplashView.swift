import SwiftUI

/// 오픈한글과 같은 꼴(2026-12-23 대표): 가운데 앱 아이콘, 아래에 일렁이는 물결 세 겹
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(.systemBackground), AppTheme.accent.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                .background(Color(.systemBackground))
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    WaveShape(phase: time * 0.8, amplitude: 15, frequency: 1.2, height: 0.32).fill(AppTheme.wave.opacity(0.2))
                    WaveShape(phase: time * 1.2, amplitude: 12, frequency: 1.5, height: 0.28).fill(AppTheme.wave.opacity(0.4))
                    WaveShape(phase: time * 1.6, amplitude: 8, frequency: 1.8, height: 0.24).fill(AppTheme.wave.opacity(0.7))
                }
            }
            VStack(spacing: 20) {
                Image("splash")
                    .resizable()
                    .frame(width: 140, height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 5)
                Text("우리 집은 전국 몇 층일까")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.accent)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("자산랭킹")
    }
}

private struct WaveShape: Shape {
    let phase: Double
    let amplitude: CGFloat
    let frequency: Double
    /// 화면 아래에서부터 물결 높이의 비율
    let height: CGFloat

    func path(in rect: CGRect) -> Path {
        let base = rect.height * (1 - height)
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        for x in stride(from: 0, through: rect.width + 4, by: 4) {
            path.addLine(to: CGPoint(x: x, y: base + sin(x / rect.width * 2 * .pi * frequency + phase) * amplitude))
        }
        path.addLine(to: CGPoint(x: rect.width + 4, y: rect.height))
        path.closeSubpath()
        return path
    }
}
