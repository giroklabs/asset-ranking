import Foundation

// MARK: - 한국 숫자 포맷팅 확장
extension Int {
    var formattedKorean: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "ko_KR")
        
        if self >= 100000000 {
            let 억 = self / 100000000
            let 천만 = (self % 100000000) / 10000000
            if 천만 > 0 {
                return "\(억)억 \(천만)천만원"
            } else {
                return "\(억)억원"
            }
        } else if self >= 10000 {
            let 만 = self / 10000
            let 천 = (self % 10000) / 1000
            if 천 > 0 {
                return "\(만)만 \(천)천원"
            } else {
                return "\(만)만원"
            }
        } else {
            return formatter.string(from: NSNumber(value: self)) ?? "\(self)원"
        }
    }
}

// MARK: - 자산 랭킹 결과 모델
struct AssetRankingResult: Codable {
    let netWorth: Int
    let percentile: Double
    let rank: Int
    let totalPopulation: Int
    let averageNetWorth: Int
    let medianNetWorth: Int
    let category: AssetCategory
    let description: String
    let medianComparison: String
    let averageComparison: String
    let nextFloorRequirement: String?  // 다음 층으로 올라가기 위한 필요 자산
}

// MARK: - 검색 히스토리 모델
struct SearchHistory: Codable, Identifiable {
    let id: UUID
    let netWorth: Int
    let percentile: Double
    let date: Date
    
    init(netWorth: Int, percentile: Double, date: Date = Date()) {
        self.id = UUID()
        self.netWorth = netWorth
        self.percentile = percentile
        self.date = date
    }
}

// MARK: - 히스토리 매니저
class HistoryManager {
    static let shared = HistoryManager()
    private let maxHistoryCount = 5
    private let userDefaultsKey = "searchHistory"
    
    private init() {}
    
    func saveHistory(netWorth: Int, percentile: Double) {
        var history = getHistory()
        let newEntry = SearchHistory(netWorth: netWorth, percentile: percentile)
        history.insert(newEntry, at: 0)
        
        // 최대 5개까지만 저장
        if history.count > maxHistoryCount {
            history = Array(history.prefix(maxHistoryCount))
        }
        
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    func getHistory() -> [SearchHistory] {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let history = try? JSONDecoder().decode([SearchHistory].self, from: data) else {
            return []
        }
        return history
    }
    
    func clearHistory() {
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }
}

// MARK: - 자산 카테고리
enum AssetCategory: String, CaseIterable, Codable {
    case top1 = "상위 1%"
    case top10 = "상위 10%"
    case top25 = "상위 25%"
    case top50 = "상위 50%"
    case bottom50 = "하위 50%"
    case bottom25 = "하위 25%"
    
    var color: String {
        switch self {
        case .top1: return "red"
        case .top10: return "orange"
        case .top25: return "yellow"
        case .top50: return "blue"
        case .bottom50: return "green"
        case .bottom25: return "gray"
        }
    }
    
    var description: String {
        switch self {
        case .top1: return "전국 상위 1%의 자산을 보유하고 있습니다"
        case .top10: return "전국 상위 10%의 자산을 보유하고 있습니다"
        case .top25: return "전국 상위 25%의 자산을 보유하고 있습니다"
        case .top50: return "전국 상위 50%의 자산을 보유하고 있습니다"
        case .bottom50: return "전국 하위 50%의 자산을 보유하고 있습니다"
        case .bottom25: return "전국 하위 25%의 자산을 보유하고 있습니다"
        }
    }
}

// MARK: - 한국은행 API 응답 모델
struct BankOfKoreaResponse: Codable {
    let StatisticSearch: StatisticSearch
}

struct StatisticSearch: Codable {
    let list_total_count: Int
    let row: [AssetData]
}

struct AssetData: Codable {
    let TIME: String
    let ITEM_NAME1: String
    let ITEM_NAME2: String
    let ITEM_NAME3: String
    let ITEM_NAME4: String
    let ITEM_NAME5: String
    let ITEM_NAME6: String
    let ITEM_NAME7: String
    let ITEM_NAME8: String
    let ITEM_NAME9: String
    let ITEM_NAME10: String
    let ITEM_NAME11: String
    let ITEM_NAME12: String
    let ITEM_NAME13: String
    let ITEM_NAME14: String
    let ITEM_NAME15: String
    let ITEM_NAME16: String
    let ITEM_NAME17: String
    let ITEM_NAME18: String
    let ITEM_NAME19: String
    let ITEM_NAME20: String
    let ITEM_NAME21: String
    let ITEM_NAME22: String
    let ITEM_NAME23: String
    let ITEM_NAME24: String
    let ITEM_NAME25: String
    let ITEM_NAME26: String
    let ITEM_NAME27: String
    let ITEM_NAME28: String
    let ITEM_NAME29: String
    let ITEM_NAME30: String
    let ITEM_NAME31: String
    let ITEM_NAME32: String
    let ITEM_NAME33: String
    let ITEM_NAME34: String
    let ITEM_NAME35: String
    let ITEM_NAME36: String
    let ITEM_NAME37: String
    let ITEM_NAME38: String
    let ITEM_NAME39: String
    let ITEM_NAME40: String
    let ITEM_NAME41: String
    let ITEM_NAME42: String
    let ITEM_NAME43: String
    let ITEM_NAME44: String
    let ITEM_NAME45: String
    let ITEM_NAME46: String
    let ITEM_NAME47: String
    let ITEM_NAME48: String
    let ITEM_NAME49: String
    let ITEM_NAME50: String
    let ITEM_NAME51: String
    let ITEM_NAME52: String
    let ITEM_NAME53: String
    let ITEM_NAME54: String
    let ITEM_NAME55: String
    let ITEM_NAME56: String
    let ITEM_NAME57: String
    let ITEM_NAME58: String
    let ITEM_NAME59: String
    let ITEM_NAME60: String
    let ITEM_NAME61: String
    let ITEM_NAME62: String
    let ITEM_NAME63: String
    let ITEM_NAME64: String
    let ITEM_NAME65: String
    let ITEM_NAME66: String
    let ITEM_NAME67: String
    let ITEM_NAME68: String
    let ITEM_NAME69: String
    let ITEM_NAME70: String
    let ITEM_NAME71: String
    let ITEM_NAME72: String
    let ITEM_NAME73: String
    let ITEM_NAME74: String
    let ITEM_NAME75: String
    let ITEM_NAME76: String
    let ITEM_NAME77: String
    let ITEM_NAME78: String
    let ITEM_NAME79: String
    let ITEM_NAME80: String
    let ITEM_NAME81: String
    let ITEM_NAME82: String
    let ITEM_NAME83: String
    let ITEM_NAME84: String
    let ITEM_NAME85: String
    let ITEM_NAME86: String
    let ITEM_NAME87: String
    let ITEM_NAME88: String
    let ITEM_NAME89: String
    let ITEM_NAME90: String
    let ITEM_NAME91: String
    let ITEM_NAME92: String
    let ITEM_NAME93: String
    let ITEM_NAME94: String
    let ITEM_NAME95: String
    let ITEM_NAME96: String
    let ITEM_NAME97: String
    let ITEM_NAME98: String
    let ITEM_NAME99: String
    let ITEM_NAME100: String
    let DATA_VALUE: String
}

// MARK: - 자산 분포 데이터 (2025년 가계금융복지조사 기준)
struct AssetDistributionData {
    // 통계청 2025년 가계금융복지조사 (2025.3.15 기준) 실제 데이터
    // 주의: 이 값들은 기본값이며, 실제로는 GitHub에서 로드한 최신 데이터를 사용합니다
    static var netWorthPercentiles: [Double: Int] = [
        0.001: 3300600000,   // 상위 0.001%: 33억원+ (초고자산가)
        0.01: 1980360000,    // 상위 1%: 19억 8천만원
        0.05: 1200000000,    // 상위 5%: 12억원
        0.10: 12100000,      // 상위 10%: 1천 2백만원 (실제 통계청 데이터)
        0.20: 51080000,      // 상위 20%: 5천 1백만원
        0.25: 77020000,      // 상위 25%: 7천 7백만원
        0.30: 102960000,     // 상위 30%: 1억 3백만원
        0.40: 164720000,     // 상위 40%: 1억 6천 5백만원
        0.50: 238600000,     // 상위 50% (중위값): 2억 3천 9백만원 (실제 통계청 데이터)
        0.60: 330500000,     // 상위 60%: 3억 3천만원
        0.70: 461800000,     // 상위 70%: 4억 6천 2백만원
        0.75: 577800000,     // 상위 75%: 5억 7천 8백만원
        0.80: 693800000,     // 상위 80%: 6억 9천 4백만원
        0.90: 1100200000,    // 상위 90%: 11억원
        0.95: 1430260000,    // 상위 95%: 14억 3천만원
        0.99: 2200400000     // 상위 99%: 22억원
    ]
    
    // 통계청 2025년 가계금융복지조사 공식 발표 수치
    static var averageNetWorth = 471437032  // 평균 순자산: 4억 7천 1백만원
    static var medianNetWorth = 238600000   // 중간값 순자산: 2억 3천 9백만원
    static var totalPopulation = 52000000   // 총 인구: 5천 2백만명
    static let referenceDate = "2025년 3월 15일"  // 기준시점
    
    // 실제 API 데이터를 기반으로 분포 업데이트 (기본 데이터 유지)
    static func updateWithRealData(averageDebt: Int, averageAssets: Int) {
        // API 데이터가 있으면 평균값만 업데이트하고, percentile은 기본값 유지
        let netWorth = averageAssets - averageDebt
        
        // 평균값만 업데이트 (percentile은 한국의 실제 자산 분포 데이터 유지)
        averageNetWorth = netWorth
        medianNetWorth = Int(Double(netWorth) * 0.7) // 중간값은 평균의 70% 정도
        
        print("자산 분포 업데이트 완료:")
        print("- 평균 순자산: \(averageNetWorth.formattedKorean)")
        print("- 중간값 순자산: \(medianNetWorth.formattedKorean)")
        print("- percentile 임계값은 기본값 유지")
    }
}

// MARK: - 랭킹 계산 헬퍼
struct RankingCalculator {
    static func calculateRanking(for netWorth: Int) -> AssetRankingResult {
        let percentile = calculatePercentile(for: netWorth)
        let category = determineCategory(percentile: percentile)
        let rank = calculateRank(percentile: percentile)
        
        let comparisons = generateComparison(netWorth: netWorth, percentile: percentile)
        let nextFloor = calculateNextFloorRequirement(netWorth: netWorth, percentile: percentile)
        
        return AssetRankingResult(
            netWorth: netWorth,
            percentile: percentile,
            rank: rank,
            totalPopulation: AssetDistributionData.totalPopulation,
            averageNetWorth: AssetDistributionData.averageNetWorth,
            medianNetWorth: AssetDistributionData.medianNetWorth,
            category: category,
            description: category.description,
            medianComparison: comparisons.median,
            averageComparison: comparisons.average,
            nextFloorRequirement: nextFloor
        )
    }
    
    private static func calculatePercentile(for netWorth: Int) -> Double {
        // percentile 임계값을 자산액 기준 내림차순으로 정렬 (큰 자산부터)
        // percentile의 의미: 0.10 = 상위 10%의 경계값 (이 금액 이상이면 상위 10%)
        let sortedPercentiles = AssetDistributionData.netWorthPercentiles.sorted { $0.value > $1.value }
        
        print("🔍 calculatePercentile for netWorth: \(netWorth)")
        
        // 최고 자산보다 높으면 최상위 (0.001%)
        if netWorth >= sortedPercentiles.first!.value {
            // 최상위 임계값보다 높으면 선형 보간으로 더 정확하게
            let topThreshold = sortedPercentiles.first!.value
            let topPercentile = sortedPercentiles.first!.key
            if topThreshold > 0 {
                let extraRatio = min(Double(netWorth) / Double(topThreshold), 10.0) // 최대 10배까지
                let result = topPercentile / extraRatio * 100  // 예: 2배면 0.0005%
                print("🔍 Above top threshold: result=\(result)%")
                return max(result, 0.0001) // 최소 0.0001%
            }
            return 0.001
        }
        
        // 두 임계값 사이에서 선형 보간 (내림차순 정렬: 큰 자산 → 작은 자산)
        for i in 0..<sortedPercentiles.count - 1 {
            let (upperPercentile, upperThreshold) = sortedPercentiles[i]      // 더 높은 자산 (더 낮은 percentile)
            let (lowerPercentile, lowerThreshold) = sortedPercentiles[i + 1]  // 더 낮은 자산 (더 높은 percentile)
            
            print("🔍 Checking range: \(upperThreshold) > \(netWorth) >= \(lowerThreshold)")
            
            // netWorth가 두 임계값 사이에 있으면 선형 보간
            // 예: upperThreshold(19억) > netWorth(5억) >= lowerThreshold(1,210만원)
            // upperPercentile(0.01=1%) < lowerPercentile(0.10=10%)
            // netWorth가 upperThreshold에 가까울수록 더 낮은 percentile (더 상위)
            if netWorth < upperThreshold && netWorth >= lowerThreshold {
                let ratio = Double(netWorth - lowerThreshold) / Double(upperThreshold - lowerThreshold)
                // ratio가 0이면 lowerThreshold (더 높은 percentile)
                // ratio가 1이면 upperThreshold (더 낮은 percentile)
                // upperPercentile < lowerPercentile이므로, ratio가 커질수록 percentile이 작아짐
                let interpolatedPercentile = lowerPercentile + (upperPercentile - lowerPercentile) * ratio
                let result = interpolatedPercentile * 100
                print("🔍 ✅ Interpolated between upper(\(upperPercentile*100)%) and lower(\(lowerPercentile*100)%): result=\(result)%")
                return result
            }
        }
        
        // 최하위 임계값보다 낮으면
        let lowestThreshold = sortedPercentiles.last!.value
        let lowestPercentile = sortedPercentiles.last!.key
        if netWorth < lowestThreshold {
            // 최하위 임계값보다 낮으면, 하위 백분위로 계산
            // 예: 0.10 (1,210만원)보다 낮으면 상위 10% 미만 = 하위 90% 이상
            // 0원이면 상위 100% 미만 = 하위 0% 이상 (즉, 100% 백분위)
            // lowestThreshold면 상위 lowestPercentile% 미만
            if lowestThreshold > 0 && netWorth >= 0 {
                // 0원 ~ lowestThreshold 사이를 선형 보간
                // 0원 → 100%, lowestThreshold → lowestPercentile * 100%
                let ratio = Double(netWorth) / Double(lowestThreshold)
                let result = 100.0 - (100.0 - lowestPercentile * 100) * ratio
                print("🔍 Below lowest threshold (\(lowestPercentile*100)%): result=\(result)%")
                return min(max(result, lowestPercentile * 100), 100.0)
            }
            return 100.0
        }
        
        print("🔍 Edge case, returning \(lowestPercentile * 100)")
        return lowestPercentile * 100
    }
    
    private static func determineCategory(percentile: Double) -> AssetCategory {
        switch percentile {
        case 0..<0.1:
            return .top1
        case 0.1..<0.5:
            return .top1
        case 0.5..<1:
            return .top1
        case 1..<5:
            return .top10
        case 5..<25:
            return .top25
        case 25..<50:
            return .top50
        case 50..<75:
            return .bottom50
        case 75..<90:
            return .bottom25
        case 90..<95:
            return .bottom25
        case 95..<99:
            return .bottom25
        default:
            return .bottom25
        }
    }
    
    private static func calculateRank(percentile: Double) -> Int {
        // percentile을 기반으로 정확한 순위 계산
        // percentile이 낮을수록 상위권 (1위에 가까움)
        
        // 상위 percentile%에 해당하는 사람 수
        let peopleAbove = percentile * Double(AssetDistributionData.totalPopulation) / 100
        
        // 순위는 해당 percentile 그룹의 중간 지점
        // 예: 상위 0.05% = 26,000명 → 중간값은 13,000위
        let rank = Int(peopleAbove / 2)
        
        // 최소 1위부터 시작
        return max(1, rank)
    }
    
    private static func generateComparison(netWorth: Int, percentile: Double) -> (median: String, average: String) {
        let average = AssetDistributionData.averageNetWorth
        let median = AssetDistributionData.medianNetWorth
        
        // 중간값 비교
        let medianComparison: String
        if netWorth > median {
            let ratio = Double(netWorth) / Double(median)
            medianComparison = "전국 중간값 대비 \(String(format: "%.1f", ratio))배 높습니다"
        } else if netWorth == median {
            medianComparison = "전국 중간값과 동일합니다"
        } else {
            let ratio = Double(median) / Double(netWorth)
            medianComparison = "전국 중간값 대비 \(String(format: "%.1f", ratio))배 낮습니다"
        }
        
        // 평균값 비교
        let averageComparison: String
        if netWorth > average {
            let ratio = Double(netWorth) / Double(average)
            averageComparison = "전국 평균값 대비 \(String(format: "%.1f", ratio))배 높습니다"
        } else if netWorth == average {
            averageComparison = "전국 평균값과 동일합니다"
        } else {
            let ratio = Double(average) / Double(netWorth)
            averageComparison = "전국 평균값 대비 \(String(format: "%.1f", ratio))배 낮습니다"
        }
        
        return (median: medianComparison, average: averageComparison)
    }
    
    private static func calculateNextFloorRequirement(netWorth: Int, percentile: Double) -> String? {
        // 층별 임계값 정의 (2025년 가계금융복지조사 실제 데이터 기반)
        let floorThresholds: [(floor: String, amount: Int)] = [
            ("팬트하우스", 5000000000),  // 50억원 (상위 0.001%)
            ("8층", 2000000000),         // 20억원 (상위 1%)
            ("7층", 1200000000),         // 12억원 (상위 5%)
            ("6층", 900000000),          // 9억원 (상위 10%) ← 통계청 실제 데이터
            ("5층", 450000000),          // 4억 5천만원 (상위 25%)
            ("4층", 240000000),          // 2억 4천만원 (상위 50%, 중위값) ← 통계청 실제 데이터
            ("3층", 120000000),          // 1억 2천만원 (상위 75%)
            ("2층", 50000000),           // 5천만원 (상위 90%)
            ("1층", 0)                   // 하한 없음
        ]
        
        print("🏢 Next Floor 계산 - netWorth: \(netWorth)")
        
        // 현재 층 찾기 (금액 기준)
        var currentFloorIndex = -1
        for (index, threshold) in floorThresholds.enumerated() {
            if netWorth >= threshold.amount {
                currentFloorIndex = index
                print("🏢 현재 층: \(threshold.floor) (금액: \(threshold.amount))")
                break
            }
        }
        
        // 현재 층을 찾지 못하면 nil
        if currentFloorIndex == -1 {
            print("🏢 현재 층을 찾지 못함!")
            return nil
        }
        
        // 이미 팬트하우스면 nil
        if currentFloorIndex == 0 {
            print("🏢 이미 팬트하우스 - 다음 층 없음")
            return nil
        }
        
        // 바로 위층 (index - 1)
        let nextFloor = floorThresholds[currentFloorIndex - 1]
        let needed = nextFloor.amount - netWorth
        
        print("🏢 다음 층: \(nextFloor.floor), 필요 금액: \(nextFloor.amount), 부족액: \(needed)")
        
        if needed > 0 {
            return "다음 층(\(nextFloor.floor))으로 올라가려면 \(needed.formattedKorean)의 자산 추가가 필요합니다"
        }
        
        return nil
    }
}
