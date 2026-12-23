import SwiftUI

/// 10층 × 창문 10개. 창문 하나가 100가구 중 한 집이고, 우리 집 창문에만 불이 켜진다.
struct ApartmentView: View {
    let result: RankingResult
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lit = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("우리 집은 \(result.floor)층")
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.nightText)
                Text("창문 하나가 100가구 중 한 집이에요")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.nightMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 4) {
                ForEach((1...10).reversed(), id: \.self) { floor in
                    floorRow(floor)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.large)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.night, in: RoundedRectangle(cornerRadius: AppTheme.radius))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("10층 아파트에서 우리 집은 \(result.floor)층, 100가구 중 \(result.place)번째")
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.4).delay(0.3)) { lit = true }
        }
    }

    private func floorRow(_ floor: Int) -> some View {
        let isMine = floor == result.floor
        return HStack(spacing: 8) {
            Text("\(floor)층")
                .font(.caption.weight(isMine ? .semibold : .regular).monospacedDigit())
                .frame(width: 32, alignment: .leading)
            HStack(spacing: 4) {
                ForEach(0..<10, id: \.self) { column in
                    // 위층 왼쪽부터 1번째
                    window(place: (10 - floor) * 10 + column + 1)
                }
            }
            Text(RankingResult.floorFrom(floor))
                .font(.caption.weight(isMine ? .semibold : .regular).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(width: 112, alignment: .trailing)
        }
        .foregroundStyle(isMine ? AppTheme.windowLit : AppTheme.nightMuted)
        .frame(height: 24)
    }

    private func window(place: Int) -> some View {
        let color: Color = place == result.place
            ? (lit ? AppTheme.windowLit : AppTheme.windowOff)
            : (place > result.place ? AppTheme.windowBelow : AppTheme.windowOff)
        return RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(maxWidth: .infinity)
            .frame(height: 16)
    }
}
