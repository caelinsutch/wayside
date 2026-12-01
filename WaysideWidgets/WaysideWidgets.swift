import SwiftUI
import WidgetKit

struct SignEntry: TimelineEntry {
    var date: Date
    var sign: Sign
}

/// The left widget only changes when the app edits the sign, which reloads it.
struct LeftProvider: TimelineProvider {
    func placeholder(in context: Context) -> SignEntry {
        SignEntry(date: .now, sign: Sign())
    }

    func getSnapshot(in context: Context, completion: @escaping (SignEntry) -> Void) {
        completion(SignEntry(date: .now, sign: SignStore.shared.load().selected))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SignEntry>) -> Void) {
        let entry = SignEntry(date: .now, sign: SignStore.shared.load().selected)
        completion(Timeline(entries: [entry], policy: .never))
    }
}

/// The right widget carries the clock, so it hands the system one entry per minute
/// and asks for a new batch when they run out. No app process is needed.
struct RightProvider: TimelineProvider {
    static let minutesPerTimeline = 240

    func placeholder(in context: Context) -> SignEntry {
        SignEntry(date: .now, sign: Sign())
    }

    func getSnapshot(in context: Context, completion: @escaping (SignEntry) -> Void) {
        completion(SignEntry(date: .now, sign: SignStore.shared.load().selected))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SignEntry>) -> Void) {
        let sign = SignStore.shared.load().selected
        let dates = Self.minuteDates(from: .now, count: Self.minutesPerTimeline)
        completion(Timeline(entries: dates.map { SignEntry(date: $0, sign: sign) }, policy: .atEnd))
    }

    /// `now`, then the start of each following minute.
    static func minuteDates(from now: Date, count: Int, calendar: Calendar = .current) -> [Date] {
        let minuteStart = calendar.dateInterval(of: .minute, for: now)?.start ?? now
        return [now] + (1..<max(count, 1)).map { minuteStart.addingTimeInterval(Double($0) * 60) }
    }
}

struct LeftWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.left, provider: LeftProvider()) { entry in
            LeftSignContent(sign: entry.sign)
                .containerBackground(entry.sign.leftBackground.color, for: .widget)
        }
        .configurationDisplayName("Left Widget")
        .description("Your sign text and three route bullets.")
        .supportedFamilies([.systemSmall])
        // StandBy removes widget backgrounds by default; the sign needs its color behind the text.
        .containerBackgroundRemovable(false)
    }
}

struct RightWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.right, provider: RightProvider()) { entry in
            RightSignContent(sign: entry.sign, date: entry.date)
                .containerBackground(entry.sign.rightBackground.color, for: .widget)
        }
        .configurationDisplayName("Right Widget")
        .description("The arrow or icon, and the clock.")
        .supportedFamilies([.systemSmall])
        // StandBy removes widget backgrounds by default; the sign needs its color behind the text.
        .containerBackgroundRemovable(false)
    }
}

@main
struct WaysideWidgetBundle: WidgetBundle {
    var body: some Widget {
        LeftWidget()
        RightWidget()
    }
}
