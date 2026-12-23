import SwiftUI

struct ResultView: View {
    let result: RankingResult

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("우리 집 순자산 \(result.netWorth.wonText)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(result.percentText)
                        .font(.largeTitle.bold().monospacedDigit())
                    Text("전국 100가구를 줄 세우면 \(result.place)번째예요")
                        .font(.body)
                }
                .padding(.bottom, 8)
                .accessibilityElement(children: .combine)

                ApartmentView(result: result)

                VStack(alignment: .leading, spacing: 0) {
                    if let next = result.toNextFloor {
                        fact("\(result.floor + 1)층까지", "\(next.wonText) 더")
                        Divider().padding(.vertical, 16)
                    }
                    fact("한가운데 집", NetWorthDistribution.median.wonText,
                         note: result.comparison(name: "한가운데 집", amount: NetWorthDistribution.median))
                    Divider().padding(.vertical, 16)
                    fact("전국 평균", NetWorthDistribution.mean.wonText,
                         note: result.comparison(name: "평균", amount: NetWorthDistribution.mean))
                }
                .cardStyle()

                VStack(alignment: .leading, spacing: 8) {
                    if result.isEstimate {
                        Text("상위 10% 안쪽은 공식 경계 금액이 없어서, 상위 10%가 가진 순자산 비율(47.0%)로 추정했어요.")
                    }
                    Text("\(NetWorthDistribution.surveyName)(\(NetWorthDistribution.referenceDate) 기준) 표를 바탕으로 계산한 참고용 값이에요. 사람이 아니라 가구를 기준으로 해요.")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(AppTheme.page)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                // 금액은 넣지 않는다
                ShareLink(item: "우리 집 순자산은 전국 아파트 \(result.floor)층, \(result.percentText)예요. 자산랭킹에서 확인했어요.\nhttps://apps.apple.com/kr/app/id6753293455") {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("결과 공유")
            }
        }
    }

    private func fact(_ title: String, _ value: String, note: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).foregroundStyle(.secondary)
                Spacer(minLength: 12)
                Text(value).fontWeight(.semibold).monospacedDigit().multilineTextAlignment(.trailing)
            }
            if let note { Text(note).font(.subheadline).foregroundStyle(.secondary) }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview { NavigationStack { ResultView(result: RankingResult(netWorth: 1_000_000_000)) } }
