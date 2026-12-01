import Foundation

/// The clock as the sign shows it: zero-padded digits plus a small AM/PM label in 12-hour time.
struct ClockText: Equatable, Sendable {
    var digits: String
    var period: String?

    init(
        date: Date,
        format: TimeFormat,
        calendar: Calendar = .current,
        locale: Locale = .current
    ) {
        let uses24Hour: Bool
        switch format {
        case .twelveHour: uses24Hour = false
        case .twentyFourHour: uses24Hour = true
        case .system: uses24Hour = Self.systemUses24Hour(locale: locale)
        }
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        let hour = parts.hour ?? 0
        let minute = parts.minute ?? 0
        if uses24Hour {
            digits = String(format: "%02d:%02d", hour, minute)
            period = nil
        } else {
            let hour12 = hour % 12 == 0 ? 12 : hour % 12
            digits = String(format: "%02d:%02d", hour12, minute)
            period = hour < 12 ? "AM" : "PM"
        }
    }

    static func systemUses24Hour(locale: Locale) -> Bool {
        let template = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) ?? ""
        return !template.contains("a")
    }
}
