import SwiftUI
import WidgetKit

struct LedgerWidgetEntry: TimelineEntry {
    let date: Date
    let total: Double
    let count: Int
}

struct LedgerTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> LedgerWidgetEntry {
        LedgerWidgetEntry(date: .now, total: 0, count: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (LedgerWidgetEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LedgerWidgetEntry>) -> Void) {
        let entry = currentEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: .now)
            ?? .now.addingTimeInterval(1_800)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func currentEntry() -> LedgerWidgetEntry {
        let entries = loadEntries()
        return LedgerWidgetEntry(
            date: .now,
            total: LedgerMath.total(for: entries),
            count: entries.count
        )
    }
}

struct LedgerWidgetView: View {
    let entry: LedgerWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Today")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(LedgerMath.formatted(entry.total))
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text("\(entry.count) \(entry.count == 1 ? "entry" : "entries")")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding()
    }
}

@main
struct LanternLedgerWidget: Widget {
    let kind = "LanternLedgerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LedgerTimelineProvider()) { entry in
            LedgerWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Lantern Ledger")
        .description("Today's total, at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
