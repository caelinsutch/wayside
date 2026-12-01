import SwiftUI

/// The sign as StandBy shows it: both widgets side by side inside a phone outline.
struct SignPreview: View {
    var sign: Sign
    /// The widget being edited is outlined and the other is dimmed. Nil shows both plainly.
    var selection: WidgetSide?
    var onSelect: ((WidgetSide) -> Void)?

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.height * 0.84, proxy.size.width * 0.4)
            HStack(spacing: side * 0.06) {
                tile(.left, side: side) { LeftSignContent(sign: sign) }
                tile(.right, side: side) {
                    TimelineView(.everyMinute) { context in
                        RightSignContent(sign: sign, date: context.date)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(.black, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(Color(white: 0.32), lineWidth: 2)
        }
    }

    private func tile(_ widget: WidgetSide, side: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        let isSelected = selection == widget
        let shape = RoundedRectangle(cornerRadius: side * 0.14, style: .continuous)
        let background = sign.background(for: widget)
        return content()
            .padding(side * 0.085)
            .frame(width: side, height: side)
            .background(isSelected && background.isBlack ? Color(red: 0, green: 0.07, blue: 0.16) : background.color, in: shape)
            .opacity(selection == nil || isSelected ? 1 : 0.3)
            .overlay { shape.strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2) }
            .contentShape(shape)
            .onTapGesture { onSelect?(widget) }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(widget.label)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
