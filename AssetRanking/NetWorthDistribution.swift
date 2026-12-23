import Foundation

/// 2026년 가계금융복지조사(국가데이터처·한국은행·금융감독원, 2026년 3월 말 기준) 순자산 분포.
/// 원표: https://www.korea.kr/briefing/pressReleaseView.do?newsId=156792146 부록 통계표 "통계표 12"(분위 경계값), 보도자료 <표 1-2>(구간별 가구 비율), <표 1-3>(10분위 점유율).
/// 조사 단위는 사람이 아니라 **가구**다.
/// 내년 자료로 바꿀 때는 이 파일만 고치고 Tests/run.sh를 돌린다.
enum NetWorthDistribution {
    static let surveyName = "2026년 가계금융복지조사"
    static let referenceDate = "2026년 3월 말"
    static let mean = 497_990_000
    static let median = 242_560_000

    /// 10분위 경계값 P10…P90. deciles[0]이 P10.
    static let deciles = [12_800_000, 53_330_000, 105_980_000, 165_950_000, 242_560_000,
                          338_680_000, 479_000_000, 716_000_000, 1_195_000_000]

    /// 이 금액보다 순자산이 적은 가구의 비율(%). 금액·비율 모두 오름차순이어야 한다.
    static let cumulative: [(amount: Int, below: Double)] = {
        // 표 1-2: 0원 미만 2.7%(0.1+2.6), 10억 이상 12.7%
        let brackets: [(Int, Double)] = [(-100_000_000, 0.1), (0, 2.7), (1_000_000_000, 87.3)]
        let points = brackets + deciles.enumerated().map { ($1, Double($0 + 1) * 10) }
        return points.sorted { $0.0 < $1.0 }.map { (amount: $0.0, below: $0.1) }
    }()

    /// 상위 10% 안쪽은 공식 경계값이 없어 파레토 분포로 추정한다.
    /// 상위 10%가 전체 순자산의 47.0%를 가지므로 그 평균은 평균 순자산의 4.7배, 여기서 지수를 구한다.
    static let topDecileShare = 0.470
    static let paretoAlpha: Double = {
        let ratio = topDecileShare * 10 * Double(mean) / Double(deciles[8])
        return ratio / (ratio - 1)
    }()

    /// 순자산이 많은 쪽에서 센 위치(%). 0에 가까울수록 많다.
    static func topPercent(of netWorth: Int) -> Double {
        let p90 = deciles[8]
        if netWorth >= p90 {
            return 10 * pow(Double(p90) / Double(netWorth), paretoAlpha)
        }
        let points = cumulative
        guard netWorth >= points[0].amount else { return 100 }
        for i in 1..<points.count where netWorth < points[i].amount {
            let low = points[i - 1], high = points[i]
            let ratio = Double(netWorth - low.amount) / Double(high.amount - low.amount)
            return 100 - (low.below + (high.below - low.below) * ratio)
        }
        return 10
    }

    /// 상위 1%에 드는 순자산(추정)
    static var topOnePercentAmount: Int {
        Int(Double(deciles[8]) * pow(10, 1 / paretoAlpha))
    }
}

struct RankingResult: Hashable {
    let netWorth: Int
    let topPercent: Double

    init(netWorth: Int) {
        self.netWorth = netWorth
        self.topPercent = NetWorthDistribution.topPercent(of: netWorth)
    }

    /// 100가구를 많은 순서로 세웠을 때 몇 번째인지(1~100)
    var place: Int { min(100, max(1, Int(topPercent.rounded(.up)))) }

    /// 1층(하위 10%)~10층(상위 10%). 한 층이 전체 가구의 10%.
    var floor: Int { NetWorthDistribution.deciles.filter { netWorth >= $0 }.count + 1 }

    var isEstimate: Bool { floor == 10 }

    var percentText: String {
        if topPercent < 1 { return "상위 1% 안" }
        if isEstimate { return "상위 약 \(min(10, Int(topPercent.rounded())))%" }
        if topPercent <= 50 { return "상위 \(Self.oneDecimal(topPercent))%" }
        let bottom = 100 - topPercent
        return bottom < 1 ? "하위 1% 안" : "하위 \(Self.oneDecimal(bottom))%"
    }

    /// 다음 층까지 모자란 금액. 10층이면 nil.
    var toNextFloor: Int? {
        floor == 10 ? nil : NetWorthDistribution.deciles[floor - 1] - netWorth
    }

    static func floorFrom(_ floor: Int) -> String {
        floor == 1 ? "\(NetWorthDistribution.deciles[0].wonText) 미만" : "\(NetWorthDistribution.deciles[floor - 2].wonText)부터"
    }

    func comparison(name: String, amount: Int) -> String {
        let gap = netWorth - amount
        if gap == 0 { return "\(name)과 같아요" }
        return "\(name)보다 \(abs(gap).wonText) \(gap > 0 ? "많아요" : "적어요")"
    }

    private static func oneDecimal(_ value: Double) -> String { String(format: "%.1f", value) }
}

extension Int {
    /// "2억 4,256만 원". 1만 원 넘는 금액은 만 원 아래를 버린다. exact면 원 단위까지 적는다.
    func wonText(exact: Bool) -> String {
        if self < 0 { return "-" + (-self).wonText(exact: exact) }
        let jo = self / 1_000_000_000_000
        let eok = self % 1_000_000_000_000 / 100_000_000
        let man = self % 100_000_000 / 10_000
        let won = self % 10_000
        var parts: [String] = []
        if jo > 0 { parts.append("\(jo.commaText)조") }
        if eok > 0 { parts.append("\(eok.commaText)억") }
        if man > 0 { parts.append("\(man.commaText)만") }
        if won > 0 && (exact || parts.isEmpty) { parts.append(won.commaText) }
        return parts.isEmpty ? "0원" : parts.joined(separator: " ") + (parts.last == won.commaText && won > 0 ? "원" : " 원")
    }

    var wonText: String { wonText(exact: false) }

    var commaText: String { formatted(.number.grouping(.automatic).locale(Locale(identifier: "ko_KR"))) }
}
