import Foundation
var failed = 0
func check(_ ok: Bool, _ name: String) { if !ok { failed += 1; print("❌", name) } }
typealias D = NetWorthDistribution

for (i, v) in D.deciles.enumerated() {
    check(abs(D.topPercent(of: v) - Double(90 - i * 10)) < 0.0001, "P\((i + 1) * 10) 위치")
    check(RankingResult(netWorth: v).floor == i + 2, "P\((i + 1) * 10) 층")
    check(RankingResult(netWorth: v - 1).floor == i + 1, "P\((i + 1) * 10) 바로 아래 층")
}
// 돈이 많아지면 상위 %는 절대 커지지 않는다(2.0.0의 버그)
var last = 101.0
for n in stride(from: -300_000_000, through: 20_000_000_000, by: 1_000_000) {
    let r = RankingResult(netWorth: n)
    check(r.topPercent <= last, "단조 \(n)"); last = r.topPercent
    check((1...100).contains(r.place) && (1...10).contains(r.floor), "범위 \(n)")
    check(abs((100 - r.place) / 10 + 1 - r.floor) == 0, "창문과 층이 다름 \(n) place \(r.place) floor \(r.floor)")
}
for i in 1..<D.cumulative.count {
    check(D.cumulative[i].amount > D.cumulative[i-1].amount && D.cumulative[i].below > D.cumulative[i-1].below, "표 순서 \(i)")
}
// 표 1-2와 비교(표에 넣지 않은 구간, 0.5%p 안)
for (amount, top) in [(100_000_000, 71.4), (200_000_000, 55.5), (300_000_000, 43.7), (400_000_000, 35.3), (500_000_000, 29.0), (1_000_000_000, 12.7)] {
    check(abs(D.topPercent(of: amount) - top) < 0.9, "구간표 \(amount): \(D.topPercent(of: amount)) vs \(top)")
}
check(238_600_000.wonText == "2억 3,860만 원", "금액 1"); check(9_999.wonText == "9,999원", "금액 2")
check(0.wonText == "0원", "금액 3"); check((-30_000_000).wonText == "-3,000만 원", "금액 4")
check(100_001_234.wonText(exact: true) == "1억 1,234원", "금액 5 " + 100_001_234.wonText(exact: true)); check(1_000_000_000_000.wonText == "1조 원", "금액 6")
for n in [-50_000_000, 0, 1, 12_100_000, 100_000_000, 242_560_000, 300_000_000, 1_000_000_000, 1_195_000_000, 1_300_000_000, 1_500_000_000, 2_200_000_000, 5_000_000_000] {
    let r = RankingResult(netWorth: n); print(n.wonText, "|", r.percentText, "|", r.floor, "층 |", r.place, "번째 |", r.toNextFloor?.wonText ?? "-")
}
print("상위 1% 추정", D.topOnePercentAmount.wonText, "alpha", D.paretoAlpha)
print(failed == 0 ? "모두 통과" : "\(failed)개 실패"); exit(failed == 0 ? 0 : 1)
