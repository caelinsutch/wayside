import SwiftUI

/// Draws one sign in any of the display layouts.
struct SignLayoutView: View {
    var layout: DisplayLayout
    var sign: Sign
    var date: Date

    var body: some View {
        GeometryReader { proxy in
            Group {
                switch layout {
                case .standBy: standBy(in: proxy.size)
                case .pad: pad(in: proxy.size)
                case .tent: tent(in: proxy.size)
                case .book: book(in: proxy.size)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sign")
    }

    private func panel(_ side: WidgetSide, radius: CGFloat, padding: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        content()
            .padding(padding)
            .background(sign.background(for: side).color, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    // MARK: StandBy

    private func standBy(in size: CGSize) -> some View {
        let gapRatio = 0.06
        let side = min(size.height, size.width / (2 + gapRatio))
        return HStack(spacing: side * gapRatio) {
            panel(.left, radius: side * 0.13, padding: side * 0.085) { LeftSignContent(sign: sign) }
                .frame(width: side, height: side)
            panel(.right, radius: side * 0.13, padding: side * 0.085) { RightSignContent(sign: sign, date: date) }
                .frame(width: side, height: side)
        }
    }

    // MARK: iPad

    /// One rule across the top, text and bullets on the left, arrow and clock on the right.
    private func pad(in size: CGSize) -> some View {
        let unit = min(size.height, size.width * 0.72)
        let inset = unit * 0.05
        let rightWidth = size.width * 0.32
        let rule = max(2, unit * 0.008)
        let leftInk = sign.leftBackground.legibleForeground.color
        let rightInk = sign.rightBackground.legibleForeground.color
        let diameter = min(unit * 0.23, (size.width - rightWidth - inset) / 3.4)
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle().frame(height: rule)
                SignTextView(text: sign.text, fontSize: unit * 0.17)
                    .padding(.top, unit * 0.05)
                    .padding(.trailing, inset)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                HStack(spacing: diameter * 0.09) {
                    ForEach(Array(sign.bullets.enumerated()), id: \.offset) { _, bullet in
                        BulletView(bullet: bullet, diameter: diameter)
                    }
                }
                .padding(.top, unit * 0.04)
            }
            .padding(.leading, inset)
            .padding(.vertical, inset)
            .foregroundStyle(leftInk)
            .background(sign.leftBackground.color)

            VStack(alignment: .trailing, spacing: 0) {
                Rectangle().frame(height: rule)
                PointerView(sign: sign)
                    .frame(width: unit * 0.3, height: unit * 0.3)
                    .padding(.top, unit * 0.05)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                ClockView(clock: ClockText(date: date, format: sign.timeFormat), height: unit * 0.12)
            }
            .padding(.trailing, inset)
            .padding(.vertical, inset)
            .frame(width: rightWidth)
            .foregroundStyle(rightInk)
            .background(sign.rightBackground.color)
        }
        .clipShape(RoundedRectangle(cornerRadius: unit * 0.05, style: .continuous))
    }

    // MARK: Folding iPhone, closed

    /// Arrow above the clock in a narrow column, with the text and bullets in a wide panel beside it.
    private func tent(in size: CGSize) -> some View {
        let gap = size.height * 0.07
        let tile = min((size.height - gap) / 2, size.width * 0.3)
        let padding = tile * 0.1
        let radius = tile * 0.16
        let ink = sign.rightBackground.legibleForeground.color
        // Line the clock's rule up with the rule above the bullets.
        let panelInner = size.height - padding * 2
        let ruleY = padding + panelInner * 0.64
        let ruleInset = max(padding, ruleY - (size.height - tile))
        return HStack(spacing: gap) {
            VStack(spacing: 0) {
                panel(.right, radius: radius, padding: tile * 0.16) { PointerView(sign: sign) }
                    .frame(width: tile, height: tile)
                Spacer(minLength: 0)
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: radius, style: .continuous).fill(sign.rightBackground.color)
                    VStack(alignment: .trailing, spacing: 0) {
                        SignDivider(height: size.height)
                        Spacer(minLength: 0)
                        ClockView(clock: ClockText(date: date, format: sign.timeFormat), height: tile * 0.3)
                    }
                    .padding(.horizontal, padding)
                    .padding(.top, ruleInset)
                    .padding(.bottom, padding * 1.4)
                }
                .frame(width: tile, height: tile)
            }
            .foregroundStyle(ink)
            panel(.left, radius: radius, padding: padding) { LeftSignContent(sign: sign) }
        }
    }

    // MARK: Folding iPhone, open

    /// A page each side of the fold, so nothing sits on the crease.
    private func book(in size: CGSize) -> some View {
        let gutter = size.width * 0.05
        let page = (size.width - gutter) / 2
        let padding = page * 0.09
        let radius = page * 0.08
        return HStack(spacing: gutter) {
            panel(.left, radius: radius, padding: padding) { LeftSignContent(sign: sign) }
                .frame(width: page)
            panel(.right, radius: radius, padding: padding) { RightSignContent(sign: sign, date: date) }
                .frame(width: page)
        }
    }
}
