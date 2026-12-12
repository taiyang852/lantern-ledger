import Foundation
import WidgetKit

@MainActor
final class LedgerStore: ObservableObject {
    @Published private(set) var entries: [LedgerEntry]

    init() {
        entries = loadEntries()
    }

    func add(title: String, amount: Double) {
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, amount != 0 else { return }
        entries.insert(LedgerEntry(title: cleaned, amount: amount), at: 0)
        persist()
    }

    func delete(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) where entries.indices.contains(index) {
            entries.remove(at: index)
        }
        persist()
    }

    func remove(_ entry: LedgerEntry) {
        entries.removeAll { $0.id == entry.id }
        persist()
    }

    var todayTotal: Double {
        LedgerMath.total(for: entries)
    }

    private func persist() {
        saveEntries(entries)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
