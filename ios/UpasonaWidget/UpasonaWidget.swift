import SwiftUI
import WidgetKit

// Home-screen widget: the next (or open) upasona with a live countdown, which slots are done today,
// and the daily mantra. The app writes the values into the shared app group
// (lib/core/home_widget/home_widget_sync.dart); the phase is worked out here, mirroring
// upasonaPhase() in lib/features/upasona/upasona_status.dart.

private let appGroup = "group.com.softvence.upasona"

struct UpasonaData {
    struct Slot {
        let label: String
        let start: Date?
        let end: Date?
        let done: Bool
    }

    let title: String
    let morning: Slot
    let evening: Slot
    let nextLabel: String
    let nextStart: Date?
    let startsIn, endsIn, allDone, dayOver, none: String
    let mantra: String

    static func load() -> UpasonaData {
        let d = UserDefaults(suiteName: appGroup)
        func str(_ k: String) -> String { d?.string(forKey: k) ?? "" }
        func date(_ k: String) -> Date? {
            guard let ms = Double(str(k)), ms > 0 else { return nil }
            return Date(timeIntervalSince1970: ms / 1000)
        }
        func slot(_ p: String) -> Slot {
            Slot(label: str("\(p)_label"), start: date("\(p)_start"), end: date("\(p)_end"), done: d?.bool(forKey: "\(p)_done") ?? false)
        }
        let mantra = [str("mantra"), str("mantra_meaning")].filter { !$0.isEmpty }.joined(separator: " · ")
        return UpasonaData(
            title: str("title").isEmpty ? "Upasona" : str("title"),
            morning: slot("m"), evening: slot("e"),
            nextLabel: str("next_label"), nextStart: date("next_start"),
            startsIn: str("lbl_starts_in"), endsIn: str("lbl_ends_in"),
            allDone: str("lbl_all_done"), dayOver: str("lbl_day_over"), none: str("lbl_none"),
            mantra: mantra
        )
    }

    var scheduled: [Slot] { [morning, evening].filter { $0.start != nil } }

    /// Moments the phase changes, for the timeline.
    var changes: [Date] {
        ([morning.start, morning.end, evening.start, evening.end, nextStart].compactMap { $0 }).sorted()
    }

    /// (headline, countdown target) at `now`.
    func phase(at now: Date) -> (String, Date?) {
        if let s = scheduled.first(where: { !$0.done && now <= ($0.end ?? .distantPast) }) {
            if let start = s.start, now < start { return ("\(s.label) · \(startsIn)", start) }
            return ("\(s.label) · \(endsIn)", s.end)
        }
        let head = scheduled.isEmpty ? none : (scheduled.allSatisfy { $0.done } ? allDone : dayOver)
        if let next = nextStart, next > now { return ("\(head)\n\(nextLabel) · \(startsIn)", next) }
        return (head, nil)
    }
}

struct UpasonaEntry: TimelineEntry {
    let date: Date
    let data: UpasonaData
}

struct UpasonaProvider: TimelineProvider {
    func placeholder(in context: Context) -> UpasonaEntry { UpasonaEntry(date: Date(), data: .load()) }

    func getSnapshot(in context: Context, completion: @escaping (UpasonaEntry) -> Void) {
        completion(UpasonaEntry(date: Date(), data: .load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UpasonaEntry>) -> Void) {
        let data = UpasonaData.load()
        let now = Date()
        // One entry now and one at each slot start/end, so the headline switches on time;
        // the countdown text itself ticks by itself (Text(.timer)).
        let entries = [UpasonaEntry(date: now, data: data)] + data.changes.filter { $0 > now }.map { UpasonaEntry(date: $0, data: data) }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(30 * 60))))
    }
}

struct UpasonaWidgetView: View {
    let entry: UpasonaEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let d = entry.data
        let (headline, target) = d.phase(at: entry.date)
        let done = d.scheduled.filter(\.done).count
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(d.title).font(.caption).bold().foregroundStyle(.orange).lineLimit(1)
                Spacer()
                if !d.scheduled.isEmpty { Text("\(done)/\(d.scheduled.count)").font(.caption).foregroundStyle(.secondary) }
            }
            Text(headline).font(.subheadline).lineLimit(2)
            if let target {
                Text(target, style: .timer).font(.system(size: 28, weight: .bold).monospacedDigit()).lineLimit(1)
            }
            HStack(spacing: 10) {
                ForEach(Array(d.scheduled.enumerated()), id: \.offset) { _, s in
                    Label(s.label, systemImage: s.done ? "checkmark.circle.fill" : "circle").font(.caption2).lineLimit(1)
                }
            }
            if family != .systemSmall && !d.mantra.isEmpty {
                Text(d.mantra).font(.caption).italic().foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct UpasonaWidget: Widget {
    let kind = "UpasonaWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: UpasonaProvider()) { entry in
            if #available(iOS 17.0, *) {
                UpasonaWidgetView(entry: entry).containerBackground(.fill.tertiary, for: .widget)
            } else {
                UpasonaWidgetView(entry: entry).padding()
            }
        }
        .configurationDisplayName("Upasona")
        .description("Next upasona countdown, today's progress and the daily mantra.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct UpasonaWidgetBundle: WidgetBundle {
    var body: some Widget { UpasonaWidget() }
}
