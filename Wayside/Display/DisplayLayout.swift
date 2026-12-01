import SwiftUI

/// How the full-screen sign is arranged. One saved sign feeds every layout.
enum DisplayLayout: String, CaseIterable, Sendable {
    /// Two widgets side by side, as in StandBy. Used on a regular iPhone.
    case standBy
    /// One wide sign across an iPad.
    case pad
    /// A folding iPhone, closed: the short, wide outer screen.
    case tent
    /// A folding iPhone, open: the inner screen, one page each side of the fold.
    case book

    enum Idiom: Sendable {
        case phone, pad
    }

    /// The shortest side an unfolded inner screen has. No slab iPhone is wider than 440 pt.
    static let bookMinShortSide: CGFloat = 500
    /// A closed folding iPhone's outer screen is squat (about 1.4:1). Slab iPhones are 1.78:1 or taller.
    static let tentMaxAspect: CGFloat = 1.6

    /// Picks the layout from the screen the app is running on.
    static func resolve(idiom: Idiom, screen: CGSize) -> DisplayLayout {
        guard idiom == .phone else { return .pad }
        let short = min(screen.width, screen.height)
        let long = max(screen.width, screen.height)
        guard short > 0 else { return .standBy }
        if short >= bookMinShortSide { return .book }
        if long / short <= tentMaxAspect { return .tent }
        return .standBy
    }
}

enum NightSchedule {
    static let startHour = 21
    static let endHour = 7

    /// True from 9 PM until 7 AM. The app has no location, so it cannot follow sunset.
    static func isNight(_ date: Date, calendar: Calendar = .current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        return hour >= startHour || hour < endHour
    }
}
