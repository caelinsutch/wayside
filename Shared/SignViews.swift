import SwiftUI
import WidgetKit

enum SignFont {
    static func bold(_ size: CGFloat) -> Font { .custom("HelveticaNeue-Bold", fixedSize: size) }
    static func condensed(_ size: CGFloat) -> Font { .custom("HelveticaNeue-CondensedBlack", fixedSize: size) }
    static func medium(_ size: CGFloat) -> Font { .custom("HelveticaNeue-Medium", fixedSize: size) }
}

enum SignMetrics {
    /// The length the sign's type and bullets are sized from: the height, capped on narrow panels.
    static func unit(for size: CGSize) -> CGFloat {
        min(size.height, size.width * 1.1)
    }
}

/// Centerline of a sign arrow pointing up; stroke it to get the heavy sign shape.
struct ArrowShape: Shape {
    var direction: ArrowDirection

    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let stroke = Self.strokeWidth(for: side)
        // A diagonal arrow can use the square's diagonal, so it is drawn longer.
        let length = side * (direction.isDiagonal ? 1.16 : 0.94)
        let tip = -length / 2 + stroke * 0.71
        let arm = length * 0.34
        var path = Path()
        path.move(to: CGPoint(x: 0, y: length / 2))
        path.addLine(to: CGPoint(x: 0, y: tip))
        path.move(to: CGPoint(x: -arm, y: tip + arm))
        path.addLine(to: CGPoint(x: 0, y: tip))
        path.addLine(to: CGPoint(x: arm, y: tip + arm))
        let transform = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .rotated(by: direction.degrees * .pi / 180)
        return path.applying(transform)
    }

    static func strokeWidth(for side: CGFloat) -> CGFloat { side * 0.2 }
}

struct ArrowGlyph: View {
    var direction: ArrowDirection

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ArrowShape(direction: direction)
                .stroke(style: StrokeStyle(
                    lineWidth: ArrowShape.strokeWidth(for: side),
                    lineCap: .butt,
                    lineJoin: .miter
                ))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel("Arrow pointing \(direction.label.lowercased())")
    }
}

/// The arrow, or the icon that replaces it.
struct PointerView: View {
    var sign: Sign

    var body: some View {
        switch sign.pointer {
        case .arrow:
            ArrowGlyph(direction: sign.direction)
        case .icon:
            Image(systemName: sign.iconName)
                .resizable()
                .scaledToFit()
                .fontWeight(.bold)
                .accessibilityLabel("Icon")
        }
    }
}

struct BulletView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    var bullet: RouteBullet
    var diameter: CGFloat

    var body: some View {
        let label = Text(bullet.text)
            .font(bullet.text.count > 1 ? SignFont.condensed(diameter * 0.62) : SignFont.bold(diameter * 0.66))
            .minimumScaleFactor(0.5)
            .lineLimit(1)
        ZStack {
            if renderingMode == .fullColor {
                Circle().fill(bullet.color.color)
                label.foregroundStyle(bullet.color.legibleForeground.color)
            } else {
                // Tinted and night StandBy drop color, so keep the letter readable with an outline.
                Circle().strokeBorder(lineWidth: max(1.5, diameter * 0.07))
                label
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityLabel(bullet.text.isEmpty ? "Empty route" : "Route \(bullet.text)")
    }
}

struct SignDivider: View {
    var height: CGFloat

    var body: some View {
        Rectangle().frame(height: max(1, height * 0.012))
    }
}

struct SignTextView: View {
    var text: String
    var fontSize: CGFloat

    var body: some View {
        let explicitLines = text.split(separator: "\n", omittingEmptySubsequences: false).count
        Text(text)
            .font(SignFont.bold(fontSize))
            .tracking(-fontSize * 0.035)
            .lineSpacing(-fontSize * 0.12)
            .minimumScaleFactor(0.25)
            // A Return from the user fixes the breaks; otherwise the text may wrap.
            .lineLimit(explicitLines > 1 ? explicitLines : Sign.maxLines)
            .multilineTextAlignment(.leading)
    }
}

struct ClockView: View {
    var clock: ClockText
    var height: CGFloat

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: height * 0.15) {
            if let period = clock.period {
                Text(period)
                    .font(SignFont.medium(height * 0.3))
                    .opacity(0.75)
            }
            Text(clock.digits)
                .font(SignFont.bold(height))
                .tracking(-height * 0.03)
                .monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .accessibilityElement(children: .combine)
    }
}

/// Left half of the sign: the text, a rule, and the three route bullets.
struct LeftSignContent: View {
    @Environment(\.showsWidgetContainerBackground) private var showsBackground
    @Environment(\.widgetRenderingMode) private var renderingMode
    var sign: Sign

    var body: some View {
        GeometryReader { proxy in
            let height = SignMetrics.unit(for: proxy.size)
            let diameter = min(height * 0.27, proxy.size.width / 3.2)
            VStack(alignment: .leading, spacing: 0) {
                SignTextView(text: sign.text, fontSize: height * 0.2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                SignDivider(height: height)
                HStack(spacing: diameter * 0.09) {
                    ForEach(Array(sign.bullets.enumerated()), id: \.offset) { _, bullet in
                        BulletView(bullet: bullet, diameter: diameter)
                    }
                }
                .frame(height: height * 0.36, alignment: .bottom)
            }
        }
        .foregroundStyle(
            sign.foreground(
                for: .left,
                showsBackground: showsBackground,
                isFullColor: renderingMode == .fullColor
            ).color
        )
    }
}

/// Right half of the sign: the arrow or icon, a rule, and the clock.
struct RightSignContent: View {
    @Environment(\.showsWidgetContainerBackground) private var showsBackground
    @Environment(\.widgetRenderingMode) private var renderingMode
    var sign: Sign
    var date: Date

    var body: some View {
        GeometryReader { proxy in
            let height = SignMetrics.unit(for: proxy.size)
            VStack(alignment: .trailing, spacing: 0) {
                PointerView(sign: sign)
                    .frame(width: height * 0.5, height: height * 0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                SignDivider(height: height)
                ClockView(clock: ClockText(date: date, format: sign.timeFormat), height: height * 0.25)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .frame(height: height * 0.36, alignment: .bottom)
            }
        }
        .foregroundStyle(
            sign.foreground(
                for: .right,
                showsBackground: showsBackground,
                isFullColor: renderingMode == .fullColor
            ).color
        )
    }
}
