import SwiftUI

enum Theme {
    static let card = Color(white: 0.11)
    static let control = Color(white: 0.2)
    static let controlSelected = Color(white: 0.38)
    static let secondaryText = Color(white: 0.6)
    static let cardRadius: CGFloat = 24
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}

struct SectionLabel: View {
    var text: String

    var body: some View {
        Text(text.uppercased())
            .font(.footnote)
            .foregroundStyle(Theme.secondaryText)
            .padding(.leading, 16)
            .padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }
}

/// The capsule switch used for Left/Right, Arrow/Icon and the time format.
struct SegmentedPill<Value: Hashable>: View {
    var options: [(value: Value, label: String)]
    @Binding var selection: Value
    var height: CGFloat = 44
    var background = Theme.card

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isSelected = option.value == selection
                Button {
                    withAnimation(.snappy(duration: 0.2)) { selection = option.value }
                } label: {
                    Text(option.label)
                        .font(.body.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .frame(height: height)
                        .background(isSelected ? Theme.controlSelected : .clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .foregroundStyle(.white)
        .padding(2)
        .background(background, in: Capsule())
    }
}

struct Swatch: View {
    var color: RGBColor
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color.color)
                .overlay { Circle().strokeBorder(.white.opacity(color.luminance < 0.05 ? 0.35 : 0), lineWidth: 1) }
                .padding(isSelected ? 4 : 0)
                .overlay { Circle().strokeBorder(isSelected ? color.ringColor : .clear, lineWidth: 2) }
                .frame(width: 34, height: 34)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

extension RGBColor {
    /// Ring around a selected swatch; black swatches need a lighter ring to show on the card.
    var ringColor: Color {
        luminance < 0.05 ? .white : color
    }
}

/// Preset swatches followed by the system color picker for any other color.
struct SwatchRow: View {
    var presets: [RGBColor]
    var names: [String]
    var selection: RGBColor
    var customLabel: String
    var onSelect: (RGBColor) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(presets.enumerated()), id: \.offset) { index, preset in
                Swatch(color: preset, isSelected: preset == selection) { onSelect(preset) }
                    .accessibilityLabel(names[index])
            }
            ColorPicker(
                customLabel,
                selection: Binding(get: { selection.color }, set: { onSelect(RGBColor($0)) }),
                supportsOpacity: false
            )
            .labelsHidden()
            .frame(maxWidth: .infinity, minHeight: 44)
        }
    }
}
