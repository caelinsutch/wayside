import Foundation

struct RouteBullet: Codable, Hashable, Sendable {
    static let maxLength = 2

    var text: String
    var color: RGBColor

    init(text: String, color: RGBColor) {
        self.text = Self.sanitize(text)
        self.color = color
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            text: try container.decode(String.self, forKey: .text),
            color: try container.decode(RGBColor.self, forKey: .color)
        )
    }

    /// Keeps the first two characters that are 0-9 or A-Z, upper-casing letters.
    static func sanitize(_ raw: String) -> String {
        let allowed = raw.uppercased().unicodeScalars.filter {
            ("0"..."9").contains($0) || ("A"..."Z").contains($0)
        }
        return String(String.UnicodeScalarView(allowed.prefix(maxLength)))
    }
}

enum ArrowDirection: String, Codable, CaseIterable, Sendable {
    case up, upRight, right, downRight, down, downLeft, left, upLeft

    /// Clockwise rotation from pointing up.
    var degrees: Double {
        Double(Self.allCases.firstIndex(of: self)!) * 45
    }

    var isDiagonal: Bool {
        Int(degrees) % 90 != 0
    }

    var label: String {
        switch self {
        case .up: "Up"
        case .upRight: "Up right"
        case .right: "Right"
        case .downRight: "Down right"
        case .down: "Down"
        case .downLeft: "Down left"
        case .left: "Left"
        case .upLeft: "Up left"
        }
    }
}

enum TimeFormat: String, Codable, CaseIterable, Sendable {
    case system, twelveHour, twentyFourHour

    var label: String {
        switch self {
        case .system: "System"
        case .twelveHour: "12-Hour"
        case .twentyFourHour: "24-Hour"
        }
    }
}

enum PointerStyle: String, Codable, CaseIterable, Sendable {
    case arrow, icon

    var label: String {
        switch self {
        case .arrow: "Arrow"
        case .icon: "Icon"
        }
    }
}

enum WidgetSide: String, Codable, CaseIterable, Sendable {
    case left, right

    var label: String {
        switch self {
        case .left: "Left Widget"
        case .right: "Right Widget"
        }
    }

    var contents: String {
        switch self {
        case .left: "Station & Routes"
        case .right: "Direction & Clock"
        }
    }
}

struct Sign: Codable, Hashable, Identifiable, Sendable {
    static let maxLines = 3
    static let maxTextLength = 60
    static let bulletCount = 3
    static let defaultIcon = "bicycle"

    var id: UUID
    var text: String
    var bullets: [RouteBullet]
    var direction: ArrowDirection
    var pointer: PointerStyle
    var iconName: String
    var timeFormat: TimeFormat
    var leftBackground: RGBColor
    var rightBackground: RGBColor

    init(
        id: UUID = UUID(),
        text: String = "Downtown\n& Uptown",
        bullets: [RouteBullet] = Sign.defaultBullets,
        direction: ArrowDirection = .upRight,
        pointer: PointerStyle = .arrow,
        iconName: String = Sign.defaultIcon,
        timeFormat: TimeFormat = .system,
        leftBackground: RGBColor = .black,
        rightBackground: RGBColor = .black
    ) {
        self.id = id
        self.text = Self.sanitizeText(text)
        self.bullets = Self.normalize(bullets)
        self.direction = direction
        self.pointer = pointer
        self.iconName = iconName.isEmpty ? Self.defaultIcon : iconName
        self.timeFormat = timeFormat
        self.leftBackground = leftBackground
        self.rightBackground = rightBackground
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decode(UUID.self, forKey: .id),
            text: try container.decodeIfPresent(String.self, forKey: .text) ?? "",
            bullets: try container.decodeIfPresent([RouteBullet].self, forKey: .bullets) ?? [],
            direction: try container.decodeIfPresent(ArrowDirection.self, forKey: .direction) ?? .upRight,
            pointer: try container.decodeIfPresent(PointerStyle.self, forKey: .pointer) ?? .arrow,
            iconName: try container.decodeIfPresent(String.self, forKey: .iconName) ?? Self.defaultIcon,
            timeFormat: try container.decodeIfPresent(TimeFormat.self, forKey: .timeFormat) ?? .system,
            leftBackground: try container.decodeIfPresent(RGBColor.self, forKey: .leftBackground) ?? .black,
            rightBackground: try container.decodeIfPresent(RGBColor.self, forKey: .rightBackground) ?? .black
        )
    }

    static let defaultBullets = [
        RouteBullet(text: "1", color: Palette.red),
        RouteBullet(text: "7", color: Palette.purple),
        RouteBullet(text: "N", color: Palette.yellow),
    ]

    /// Short name for lists: the sign text on one line.
    var title: String {
        let joined = text.split(whereSeparator: \.isNewline).joined(separator: " ")
        return joined.isEmpty ? "Untitled sign" : joined
    }

    func background(for side: WidgetSide) -> RGBColor {
        side == .left ? leftBackground : rightBackground
    }

    /// The color for a half's text, rule, pointer and clock.
    /// When the system drops or recolors the widget background (accented and vibrant
    /// rendering, such as StandBy at night), the content sits on a dark surface, so it is white.
    func foreground(for side: WidgetSide, showsBackground: Bool, isFullColor: Bool) -> RGBColor {
        guard showsBackground, isFullColor else { return RGBColor(hex: 0xFFFFFF) }
        return background(for: side).legibleForeground
    }

    mutating func setBackground(_ color: RGBColor, for side: WidgetSide) {
        if side == .left { leftBackground = color } else { rightBackground = color }
    }

    mutating func setBulletText(_ raw: String, at index: Int) {
        guard bullets.indices.contains(index) else { return }
        bullets[index].text = RouteBullet.sanitize(raw)
    }

    mutating func setBulletColor(_ color: RGBColor, at index: Int) {
        guard bullets.indices.contains(index) else { return }
        bullets[index].color = color
    }

    /// At most three lines (extra Returns become spaces) and a bounded length.
    static func sanitizeText(_ raw: String) -> String {
        let lines = raw
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map(String.init)
        var kept = Array(lines.prefix(maxLines))
        if lines.count > maxLines {
            let overflow = lines.dropFirst(maxLines).filter { !$0.isEmpty }
            if !overflow.isEmpty {
                kept[maxLines - 1] = ([kept[maxLines - 1]] + overflow)
                    .filter { !$0.isEmpty }
                    .joined(separator: " ")
            }
        }
        return String(kept.joined(separator: "\n").prefix(maxTextLength))
    }

    /// Always exactly three bullets: extras are dropped, gaps are filled with blanks.
    static func normalize(_ bullets: [RouteBullet]) -> [RouteBullet] {
        var result = Array(bullets.prefix(bulletCount))
        while result.count < bulletCount {
            result.append(RouteBullet(text: "", color: Palette.gray))
        }
        return result
    }
}

enum Palette {
    static let red = RGBColor(hex: 0xEE352E)
    static let orange = RGBColor(hex: 0xFF6319)
    static let yellow = RGBColor(hex: 0xFCCC0A)
    static let green = RGBColor(hex: 0x6CBE45)
    static let blue = RGBColor(hex: 0x0039A6)
    static let purple = RGBColor(hex: 0xB933AD)
    static let gray = RGBColor(hex: 0xE6E6E6)

    /// The seven bullet presets, in swatch order.
    static let bullets = [red, orange, yellow, green, blue, purple, gray]

    /// Background presets for a widget.
    static let backgrounds = [
        RGBColor.black,
        RGBColor(hex: 0x1058F0),
        RGBColor(hex: 0x44F00E),
        RGBColor(hex: 0xFF66A8),
        RGBColor(hex: 0x7A1F2B),
        RGBColor(hex: 0xFF7A1A),
        RGBColor(hex: 0x7B2FCB),
    ]
}
