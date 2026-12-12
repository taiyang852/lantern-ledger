import Foundation

enum AppGroup {
    static let identifier = "group.com.vikramrohan.lanternledger"
    static let entriesKey = "ledger.entries.v1"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}

struct LedgerEntry: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var amount: Double
    var createdAt: Date

    init(id: UUID = UUID(), title: String, amount: Double, createdAt: Date = .now) {
        self.id = id
        self.title = title
        self.amount = amount
        self.createdAt = createdAt
    }
}

enum LedgerMath {
    static func total(for entries: [LedgerEntry], on date: Date = .now) -> Double {
        entries
            .filter { Calendar.current.isDate($0.createdAt, inSameDayAs: date) }
            .reduce(0) { $0 + $1.amount }
    }

    static func formatted(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = Locale.current.currency?.identifier ?? "USD"
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
}

func loadEntries() -> [LedgerEntry] {
    guard let data = AppGroup.defaults.data(forKey: AppGroup.entriesKey) else { return [] }
    return (try? JSONDecoder().decode([LedgerEntry].self, from: data)) ?? []
}

func saveEntries(_ entries: [LedgerEntry]) {
    guard let data = try? JSONEncoder().encode(entries) else { return }
    AppGroup.defaults.set(data, forKey: AppGroup.entriesKey)
}
