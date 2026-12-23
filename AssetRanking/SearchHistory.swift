import Foundation

/// 순위는 저장하지 않는다. 2.0.0까지 저장된 순위가 틀렸고, 통계가 바뀌면 다시 계산해야 하기 때문이다.
struct SearchHistory: Codable, Identifiable {
    let id: UUID
    let netWorth: Int
    let date: Date
}

enum HistoryStore {
    private static let key = "searchHistory"
    private static let limit = 5

    static func load() -> [SearchHistory] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([SearchHistory].self, from: data)) ?? []
    }

    @discardableResult
    static func add(_ netWorth: Int) -> [SearchHistory] {
        let rest = load().filter { $0.netWorth != netWorth }
        let items = Array(([SearchHistory(id: UUID(), netWorth: netWorth, date: Date())] + rest).prefix(limit))
        UserDefaults.standard.set(try? JSONEncoder().encode(items), forKey: key)
        return items
    }

    static func clear() { UserDefaults.standard.removeObject(forKey: key) }
}
